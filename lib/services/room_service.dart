import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import '../engine/tambola.dart';
import 'one_at_a_time.dart';
import 'room_code.dart';

const maxPlayers = 20;

/// Longest message a player can type.
const maxMessage = 120;

/// How long players may still claim after the 90th number, in seconds.
const lastCallSeconds = 30;

class RoomException implements Exception {
  const RoomException(this.message);
  final String message;
  @override
  String toString() => message;
}

class Player {
  Player.fromMap(this.slot, Map<Object?, Object?> m)
    : uid = m['uid'] as String,
      name = m['name'] as String,
      photo = m['photo'] as String? ?? '',
      connected = m['connected'] as bool,
      seenAt = (m['seenAt'] as num?)?.toInt() ?? 0;

  final String slot;
  final String uid;
  final String name;
  final String photo;
  final bool connected;
  final int seenAt;
}

class Message {
  Message.fromMap(this.id, Map<Object?, Object?> m)
    : slot = m['slot'] as String,
      text = m['text'] as String;

  final String id;
  final String slot;
  final String text;
}

class Game {
  Game.fromMap(Map<Object?, Object?> m)
    : id = m['id'] as String,
      tickets = {
        for (final e in (m['tickets'] as Map).entries)
          e.key as String: [
            for (final t in (e.value as String).split('|')) Ticket.parse(t),
          ],
      },
      live = Live.fromMap(m['live'] as Map),
      at = ((m['live'] as Map)['at'] as num).toInt();

  final String id;

  /// Each player's tickets, by slot.
  final Map<String, List<Ticket>> tickets;
  final Live live;

  /// Server time of the latest number, or of the start.
  final int at;
}

class Room {
  Room.fromMap(this.code, Map<Object?, Object?> m)
    : hostSlot = (m['meta'] as Map)['hostSlot'] as String,
      inLobby = (m['meta'] as Map)['status'] == 'lobby',
      seconds = ((m['meta'] as Map)['seconds'] as num).toInt(),
      ticketsEach = ((m['meta'] as Map)['tickets'] as num).toInt(),
      players = [
        for (final e in ((m['players'] as Map?) ?? const {}).entries)
          Player.fromMap(e.key as String, e.value as Map),
      ]..sort((a, b) => _number(a.slot).compareTo(_number(b.slot))),
      game = m['game'] == null ? null : Game.fromMap(m['game'] as Map),
      chat = _chat(m['chat']);

  static int _number(String slot) => int.parse(slot.substring(1));

  /// The database's own keys sort by time.
  static List<Message> _chat(Object? raw) {
    final all = (raw as Map?) ?? const {};
    final keys = all.keys.cast<String>().toList()..sort();
    return [for (final k in keys) Message.fromMap(k, all[k] as Map)];
  }

  final String code;
  final String hostSlot;
  final bool inLobby;

  /// Seconds between numbers.
  final int seconds;
  final int ticketsEach;

  /// In slot order.
  final List<Player> players;
  final Game? game;

  /// Oldest first.
  final List<Message> chat;

  Player? player(String? uid) => players.where((p) => p.uid == uid).firstOrNull;
  Player? at(String? slot) => players.where((p) => p.slot == slot).firstOrNull;
  Player? get host => at(hostSlot);
  List<Player> get connected => players.where((p) => p.connected).toList();

  /// Whether this person has tickets in an unfinished game here.
  bool isPlaying(String uid) {
    final g = game;
    return g != null &&
        !g.live.over &&
        g.tickets.containsKey(player(uid)?.slot);
  }
}

class RoomService {
  final _db = FirebaseDatabase.instance;
  final _random = Random.secure();
  final _changes = OneAtATime();

  static const _now = ServerValue.timestamp;

  DatabaseReference _room(String code) => _db.ref('housefull/rooms/$code');
  DatabaseReference _user(String uid) => _db.ref('housefull/users/$uid');

  /// Shared with Ludo Adda, so friends see one name in both games.
  DatabaseReference _name(String uid) => _db.ref('users/$uid/name');

  Stream<Room?> watch(String code) =>
      _room(code).onValue.map((e) => _read(code, e.snapshot));

  Stream<bool> get online =>
      _db.ref('.info/connected').onValue.map((e) => e.snapshot.value == true);

  Stream<int> get clockOffset => _db
      .ref('.info/serverTimeOffset')
      .onValue
      .map((e) => (e.snapshot.value as num?)?.toInt() ?? 0);

  Room? _read(String code, DataSnapshot s) {
    final value = s.value;
    if (value is! Map || value['meta'] is! Map) return null;
    return Room.fromMap(code, value);
  }

  Future<Room?> _get(String code) async => _read(code, await _room(code).get());

  Map<String, Object> _me(User user, String name) => {
    'uid': user.uid,
    'name': name,
    'photo': (user.photoURL ?? '').length > 1000 ? '' : user.photoURL ?? '',
    'connected': true,
  };

  /// The name this person chose, or null when they have not chosen one yet.
  Stream<String?> name(String uid) =>
      _name(uid).onValue.map((e) => e.snapshot.value as String?);

  Future<void> setName(String uid, String name) => _name(uid).set(name);

  Future<String> create(User user, String name) async {
    await _leaveOldRoom(user.uid);
    for (var attempt = 0; attempt < 4; attempt++) {
      final code = newCode(_random);
      try {
        await _room(code).set({
          'meta': {
            'hostSlot': 'p0',
            'status': 'lobby',
            'createdAt': _now,
            'seconds': 7,
            'tickets': 1,
          },
          'players': {'p0': _me(user, name)},
        });
      } on FirebaseException catch (e) {
        // The rules refuse a code that is already taken.
        if (!_denied(e)) rethrow;
        continue;
      }
      await _user(user.uid).child('currentRoom').set(code);
      return code;
    }
    throw const RoomException('Could not create a room. Please try again.');
  }

  Future<void> join(String code, User user, String name) async {
    final room = await _get(code);
    if (room == null) {
      throw const RoomException(
        'Room not found. Check the code, or ask your friend for a new link.',
      );
    }
    final me = room.player(user.uid);
    if (me != null) {
      if (me.name != name) {
        await _room(code).child('players/${me.slot}/name').set(name);
      }
    } else {
      if (!room.inLobby) {
        throw const RoomException(
          'The show has already started. Ask your friends to call you for the next one.',
        );
      }
      if (!await _takeSlot(room, user, name)) {
        throw const RoomException(
          'This room is house full! It already has $maxPlayers players.',
        );
      }
    }
    await _leaveOldRoom(user.uid, except: code);
    await _user(user.uid).child('currentRoom').set(code);
  }

  Future<bool> _takeSlot(Room room, User user, String name) async {
    final taken = room.players.map((p) => p.slot).toSet();
    for (var i = 0; i < maxPlayers; i++) {
      final slot = 'p$i';
      if (taken.contains(slot)) continue;
      try {
        await _room(room.code).child('players/$slot').set(_me(user, name));
        return true;
      } on FirebaseException catch (e) {
        // Someone else took this slot first, so try the next one.
        if (!_denied(e)) rethrow;
      }
    }
    return false;
  }

  Future<void> _leaveOldRoom(String uid, {String? except}) async {
    final code = (await _user(uid).child('currentRoom').get()).value;
    if (code is String && code != except) await leave(code, uid);
  }

  /// The room this person can go back to, saving any result they missed.
  Future<Room?> resumable(String uid) async {
    final code = (await _user(uid).child('currentRoom').get()).value;
    if (code is! String) return null;
    final room = await _get(code);
    if (room != null && room.player(uid) != null) {
      if (room.game?.live.over ?? false) await saveResult(room, uid);
      if (room.inLobby || room.isPlaying(uid)) return room;
    }
    await _user(uid).child('currentRoom').remove();
    return null;
  }

  Future<void> leave(String code, String uid) async {
    final room = await _get(code);
    final me = room?.player(uid);
    if (room != null && me != null) {
      final slot = _room(code).child('players/${me.slot}');
      await slot.onDisconnect().cancel();
      final alone = room.connected.every((p) => p.uid == uid);
      if (alone && room.hostSlot == me.slot) {
        await _room(code).remove();
      } else if (room.inLobby) {
        await slot.remove();
      } else {
        // Keep the seat, so the others still see the name, and the player can
        // come back to the same tickets.
        await slot.update({'connected': false, 'seenAt': _now});
      }
    }
    await _user(uid).child('currentRoom').remove();
  }

  Future<void> setSpeed(String code, int seconds) =>
      _room(code).child('meta/seconds').set(seconds);

  Future<void> setTickets(String code, int tickets) =>
      _room(code).child('meta/tickets').set(tickets);

  Future<void> start(Room room) {
    final here = room.connected;
    if (here.length < 2) {
      throw const RoomException('You need at least 2 players to start.');
    }
    return _room(room.code).update({
      for (final p in room.players)
        if (!p.connected) 'players/${p.slot}': null,
      'meta/status': 'playing',
      'game': {
        'id': '${room.code}-${DateTime.now().millisecondsSinceEpoch}',
        'tickets': {
          for (final p in here)
            p.slot: [
              for (var i = 0; i < room.ticketsEach; i++) Ticket.random(_random),
            ].join('|'),
        },
        'live': {
          ...const Live(called: []).toMap(),
          'by': room.hostSlot,
          'at': _now,
        },
      },
    });
  }

  Future<void> playAgain(Room room) => _room(room.code).update({
    for (final p in room.players)
      if (!p.connected) 'players/${p.slot}': null,
    'meta/status': 'lobby',
    'game': null,
    'chat': null,
  });

  /// Calls the next number. Does nothing when someone else called it first.
  Future<void> callNumber(String code, String slot, int expected) =>
      _change(code, slot, (live) {
        if (live.called.length != expected || live.over) return null;
        return live.call(_random);
      });

  Future<ClaimResult> claim(
    String code,
    String slot,
    Prize prize,
    List<Ticket> tickets,
    List<Set<int>> stamped,
  ) async {
    var result = ClaimResult.over;
    final saved = await _change(code, slot, (live) {
      final (r, next) = live.claim(prize, slot, tickets, stamped);
      result = r;
      return identical(next, live) ? null : next;
    });
    final changes = result == ClaimResult.won || result == ClaimResult.bogey;
    if (changes && !saved) {
      throw const RoomException('Claim did not reach. Press it again!');
    }
    return result;
  }

  /// Firebase joins overlapping changes from one device into a single write. The
  /// rules refuse a number and a claim together, so they go one after another.
  Future<bool> _change(String code, String slot, Live? Function(Live) action) =>
      _changes.run(() async {
        try {
          final result = await _room(code)
              .child('game/live')
              .runTransaction((raw) {
                if (raw == null) return Transaction.success(null);
                final old = Live.fromMap(raw as Map);
                final next = action(old);
                if (next == null) return Transaction.abort();
                final newNumber = next.called.length != old.called.length;
                return Transaction.success({
                  ...next.toMap(),
                  'by': slot,
                  'at': newNumber ? _now : raw['at'],
                });
              }, applyLocally: false);
          return result.committed && result.snapshot.exists;
        } on FirebaseException catch (e) {
          if (_denied(e)) return false;
          rethrow;
        }
      });

  Future<void> say(String code, String slot, String text) =>
      _room(code)
          .child('chat')
          .push()
          .set({'slot': slot, 'text': text, 'at': _now});

  Future<void> claimHost(String code, String slot) =>
      _room(code).child('meta/hostSlot').set(slot);

  /// Marks this player connected, and disconnected when their link drops.
  Future<void> appear(String code, String slot) async {
    final ref = _room(code).child('players/$slot');
    await ref.onDisconnect().update({'connected': false, 'seenAt': _now});
    await ref.update({'connected': true});
  }

  /// Keyed by game, so saving twice cannot count twice.
  Future<void> saveResult(Room room, String uid) async {
    final game = room.game!;
    final slot = room.player(uid)?.slot;
    if (!game.tickets.containsKey(slot)) return;
    await _user(uid).child('results/${game.id}').set({
      'points': game.live.points(slot!),
      'house': game.live.wins[Prize.house] == slot,
      'at': _now,
    });
  }

  Stream<({int games, int points, int houses})> record(String uid) => _user(uid)
      .child('results')
      .onValue
      .map((e) {
        final all = ((e.snapshot.value as Map?)?.values ?? const [])
            .cast<Map>();
        return (
          games: all.length,
          points: all.fold(0, (sum, r) => sum + (r['points'] as num).toInt()),
          houses: all.where((r) => r['house'] == true).length,
        );
      });

  static bool _denied(FirebaseException e) => '${e.code} ${e.message}'
      .toLowerCase()
      .contains(RegExp('permission.denied'));
}
