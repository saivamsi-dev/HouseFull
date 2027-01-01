import 'dart:async';

import 'package:flutter/foundation.dart';

import '../engine/tambola.dart';
import '../platform/platform.dart' as platform;
import 'room_service.dart';

/// Keeps one open room running: presence, calling numbers, host handover, this
/// player's stamps, and results.
class GameController extends ChangeNotifier {
  GameController(this._service, this.code, this.uid) {
    _subs = [
      _service.clockOffset.listen((v) => _offset = v),
      _service.online.listen(_onOnline),
      _service
          .watch(code)
          .listen(
            _onRoom,
            onError: (_) {
              closed = true;
              notifyListeners();
            },
          ),
    ];
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
  }

  final RoomService _service;
  final String code;
  final String uid;

  Room? room;
  bool online = true;

  /// The room was deleted, or this player is no longer in it.
  bool closed = false;

  /// The prize being claimed right now.
  Prize? claiming;

  /// The numbers stamped on each of this player's tickets.
  List<Set<int>> stamped = [];

  late final List<StreamSubscription<Object?>> _subs;
  late final Timer _ticker;
  int _offset = 0;
  bool _disposed = false;
  String? _gameId;
  String? _saved;
  DateTime _retryAt = DateTime(0);

  int get now => DateTime.now().millisecondsSinceEpoch + _offset;
  Player? get me => room?.player(uid);
  bool get isHost => me != null && me!.slot == room!.hostSlot;
  Game? get game => room?.game;
  List<Ticket> get tickets => game?.tickets[me?.slot] ?? const [];

  /// Time between numbers. The wait after the last number is longer.
  int get _gap =>
      (game!.live.called.length == 90 ? lastCallSeconds : room!.seconds) * 1000;

  /// From 0, just called, to 1, the next number is due.
  double get untilNext => ((now - game!.at) / _gap).clamp(0.0, 1.0);

  /// Stamps or unstamps a number. False when it has not been called.
  bool stamp(int ticket, int number) {
    final g = game;
    if (g == null || g.live.over || !g.live.called.contains(number)) {
      return false;
    }
    final marks = stamped[ticket];
    if (!marks.remove(number)) marks.add(number);
    platform.remember(
      'housefull-stamps',
      '${g.id};${stamped.map((s) => s.join(',')).join(';')}',
    );
    notifyListeners();
    return true;
  }

  void _restoreStamps(Game g) {
    _gameId = g.id;
    final parts = platform.recall('housefull-stamps').split(';');
    final mine = parts.first == g.id
        ? parts.skip(1).toList()
        : const <String>[];
    stamped = [
      for (var i = 0; i < tickets.length; i++)
        {
          if (i < mine.length)
            for (final n in mine[i].split(',')) ?int.tryParse(n),
        },
    ];
  }

  Future<ClaimResult> claim(Prize prize) async {
    if (!online) throw const RoomException('You are offline. Wait a moment.');
    claiming = prize;
    notifyListeners();
    try {
      return await _service.claim(code, me!.slot, prize, tickets, stamped);
    } finally {
      claiming = null;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> say(String text) async {
    final slot = me?.slot;
    if (slot == null || !online) {
      throw const RoomException('You are offline. Message not sent.');
    }
    await _service.say(code, slot, text);
  }

  Future<void> setSpeed(int seconds) => _service.setSpeed(code, seconds);
  Future<void> setTickets(int count) => _service.setTickets(code, count);
  Future<void> start() => _service.start(room!);
  Future<void> playAgain() => _service.playAgain(room!);

  void _onOnline(bool value) {
    online = value;
    final slot = me?.slot;
    if (value && slot != null) _quietly(_service.appear(code, slot));
    notifyListeners();
  }

  void _onRoom(Room? next) {
    final hadPlace = me != null;
    room = next;
    closed = next == null || me == null;
    if (!closed) {
      // Also covers closing one of two tabs: the other one reappears.
      if (online && (!hadPlace || !me!.connected)) {
        _quietly(_service.appear(code, me!.slot));
      }
      final g = game;
      if (g != null && g.id != _gameId) _restoreStamps(g);
      if (g != null && g.live.over && _saved != g.id) {
        _saved = g.id;
        _quietly(_service.saveResult(next!, uid));
      }
    }
    notifyListeners();
  }

  void _tick() {
    if (room == null || closed) return;
    _claimHostIfGone();
    _callIfDue();
  }

  void _claimHostIfGone() {
    if (!online || isHost || DateTime.now().isBefore(_retryAt)) return;
    final host = room!.host;
    final gone = host == null || (!host.connected && now - host.seenAt > 31000);
    if (!gone || room!.connected.firstOrNull?.uid != uid) return;
    _retryAt = DateTime.now().add(const Duration(seconds: 3));
    _quietly(_service.claimHost(code, me!.slot));
  }

  /// The host's device calls the numbers. The others wait a little longer, one
  /// after another, and step in only when it stays silent.
  void _callIfDue() {
    final g = game;
    if (!online || g == null || g.live.over) return;
    if (DateTime.now().isBefore(_retryAt)) return;
    final others = room!.connected.where((p) => p.slot != room!.hostSlot);
    final order = isHost
        ? 0
        : 1 + others.toList().indexWhere((p) => p.uid == uid);
    if (now - g.at - _gap < order * 1500) return;
    _retryAt = DateTime.now().add(const Duration(milliseconds: 1500));
    _quietly(_service.callNumber(code, me!.slot, g.live.called.length));
  }

  /// Background work: a failure here is retried on the next tick or event.
  void _quietly(Future<void> work) {
    unawaited(work.catchError((Object e) => debugPrint('HouseFull: $e')));
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}
