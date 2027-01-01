import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../engine/calls.dart';
import '../engine/tambola.dart';
import '../platform/platform.dart' as platform;
import '../services/game_controller.dart';
import '../services/room_service.dart';
import '../theme.dart';
import 'claim_bar.dart';
import 'common.dart';
import 'game_view.dart';
import 'lobby.dart';
import 'result_view.dart';

class RoomScreen extends StatefulWidget {
  const RoomScreen({
    super.key,
    required this.code,
    required this.user,
    required this.name,
    required this.rooms,
    required this.onExit,
  });

  final String code;
  final User user;
  final String name;
  final RoomService rooms;
  final VoidCallback onExit;

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {
  GameController? _game;
  String? _error;
  bool _leaving = false;

  // What has been heard already. Null before the first look at the room, so
  // that reopening it does not replay old sounds.
  int? _playersHeard;
  int? _messagesHeard;
  Live? _liveHeard;
  String? _gameHeard;
  bool _heartHeard = false;
  Timer? _voice;

  @override
  void initState() {
    super.initState();
    unawaited(_enter());
  }

  Future<void> _enter() async {
    try {
      await widget.rooms.join(widget.code, widget.user, widget.name);
      if (!mounted) return;
      platform.keepAwake(true);
      setState(() {
        _game = GameController(widget.rooms, widget.code, widget.user.uid)
          ..addListener(_playSounds);
      });
    } on RoomException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on Exception catch (e) {
      debugPrint('HouseFull: $e');
      if (mounted) {
        setState(
          () => _error = 'Could not open the room. Check your internet.',
        );
      }
    }
  }

  /// All sounds of the room, for every player.
  void _playSounds() {
    final room = _game?.room;
    if (room == null) return;
    final here = room.connected.length;
    if (room.inLobby && here > (_playersHeard ?? here)) {
      platform.playSound('join');
    }
    final messages = room.chat.length;
    if (messages > (_messagesHeard ?? messages)) platform.playSound('emoji');

    final g = room.game;
    if (g != null) {
      // Null only when this page opened in the middle of a game.
      final old = g.id == _gameHeard ? _liveHeard : null;
      if (old == null) {
        if (_playersHeard != null) platform.playSound('start');
        _heartHeard = false;
      } else if (!identical(old, g.live)) {
        _playLive(old, g.live, room.player(widget.user.uid)?.slot);
      }
      _gameHeard = g.id;
      _liveHeard = g.live;
    }
    _playersHeard = here;
    _messagesHeard = messages;
  }

  void _playLive(Live old, Live live, String? mySlot) {
    if (live.called.length > old.called.length) {
      platform.playSound('ball');
      final number = live.called.last;
      _voice?.cancel();
      _voice = Timer(const Duration(milliseconds: 620), () {
        final (line, telugu) = calls[number - 1];
        platform.call(number, line, telugu);
      });
      if (live.called.length == 90) platform.playSound('last', 1200);
      final out = live.called.toSet();
      if (!_heartHeard && _game!.tickets.any((t) => t.leftForHouse(out) == 1)) {
        _heartHeard = true;
        platform.playSound('heart', 900);
      }
    }
    for (final e in live.wins.entries) {
      if (old.wins.containsKey(e.key)) continue;
      if (e.key == Prize.house) {
        _voice?.cancel();
        platform.hush();
        platform.playSound('house');
      } else {
        platform.playSound(e.value == mySlot ? 'mine' : 'prize');
      }
    }
    for (final e in live.blocked.entries) {
      if (old.blocked[e.key] != e.value) platform.playSound('bogey');
    }
  }

  @override
  void dispose() {
    _voice?.cancel();
    platform.hush();
    platform.keepAwake(false);
    _game?.dispose();
    super.dispose();
  }

  Future<void> _leave() async {
    final playing = _game?.room?.isPlaying(widget.user.uid) ?? false;
    if (playing &&
        !await confirm(
          context,
          title: 'Leave the show?',
          body: 'Your seat is kept. Open the same link to come back to your tickets.',
          yes: 'Leave',
          no: 'Keep playing',
        )) {
      return;
    }
    if (!mounted) return;
    setState(() => _leaving = true);
    // Stop presence first, or it would mark this player connected again.
    _game?.dispose();
    _game = null;
    try {
      await widget.rooms.leave(widget.code, widget.user.uid);
    } on Exception catch (e) {
      debugPrint('HouseFull: $e');
    }
    if (mounted) widget.onExit();
  }

  Future<void> _claim(Prize prize) => _try(() async {
    final result = await _game!.claim(prize);
    if (!mounted) return;
    // Wins and bogeys are shown to the whole room by the game screen.
    final note = switch (result) {
      ClaimResult.taken => 'Ayyo, just missed! ${prize.label} is already gone.',
      ClaimResult.notStamped =>
        'You have it! Stamp the called numbers first, then press again.',
      ClaimResult.blocked => 'Wait for the bogey to finish.',
      ClaimResult.over => 'The show is over.',
      ClaimResult.won || ClaimResult.bogey => null,
    };
    if (note == null) return;
    platform.playSound('nope');
    showNote(context, note, above: claimBarHeight);
  });

  Future<void> _try(Future<void> Function() work) async {
    try {
      await work();
    } on RoomException catch (e) {
      if (!mounted) return;
      platform.playSound('nope');
      showNote(context, e.message, above: claimBarHeight);
    } on Exception catch (e) {
      debugPrint('HouseFull: $e');
      if (mounted) showNote(context, 'That did not work. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) return _message(_error!);
    final game = _game;
    if (_leaving || game == null) return const Loading();
    return ListenableBuilder(
      listenable: game,
      builder: (context, _) {
        if (game.closed) return _message('This room is closed.');
        final room = game.room;
        if (room == null) return const Loading();
        final Widget child;
        if (room.inLobby || room.game == null) {
          child = LobbyView(
            game: game,
            onLeave: _leave,
            onStart: () => _try(game.start),
            onSpeed: (v) => _try(() => game.setSpeed(v)),
            onTickets: (v) => _try(() => game.setTickets(v)),
          );
        } else if (room.game!.live.over) {
          child = ResultView(
            game: game,
            onPlayAgain: () => _try(game.playAgain),
            onLeave: _leave,
          );
        } else {
          child = GameView(
            key: ValueKey(room.game!.id),
            game: game,
            onLeave: _leave,
            onClaim: _claim,
            onSay: (text) => _try(() => game.say(text)),
          );
        }
        return Stack(
          children: [
            child,
            if (!game.online)
              const Align(
                alignment: Alignment.topCenter,
                child: SafeArea(child: _Reconnecting()),
              ),
          ],
        );
      },
    );
  }

  Widget _message(String text) => PageFrame(
    children: [
      const Wordmark(),
      const SizedBox(height: 20),
      Text(text, textAlign: TextAlign.center, style: display(21)),
      const SizedBox(height: 20),
      ChunkyButton(
        label: 'Go home',
        icon: Icons.home_rounded,
        onPressed: widget.onExit,
      ),
    ],
  );
}

class _Reconnecting extends StatelessWidget {
  const _Reconnecting();
  @override
  Widget build(BuildContext context) => Material(
    color: bulb,
    borderRadius: BorderRadius.circular(20),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text('Reconnecting…', style: display(16, color: ink)),
    ),
  );
}
