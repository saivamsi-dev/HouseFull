import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../engine/tambola.dart';
import '../platform/platform.dart' as platform;
import '../services/game_controller.dart';
import '../theme.dart';
import 'chat.dart';
import 'claim_bar.dart';
import 'common.dart';
import 'confetti.dart';
import 'number_board.dart';
import 'players_strip.dart';
import 'stage.dart';
import 'ticket_card.dart';

/// Something everyone should notice.
typedef Shout = ({
  String title,
  String detail,
  Color color,
  bool mine,
  bool party,
});

class GameView extends StatefulWidget {
  const GameView({
    super.key,
    required this.game,
    required this.onLeave,
    required this.onClaim,
    required this.onSay,
  });

  final GameController game;
  final VoidCallback onLeave;
  final ValueChanged<Prize> onClaim;
  final ValueChanged<String> onSay;

  @override
  State<GameView> createState() => _GameViewState();
}

class _GameViewState extends State<GameView> {
  bool _chatOpen = false;
  bool _muted = platform.isMuted;
  bool _callerMuted = platform.isCallerMuted;

  late Live _seen = widget.game.game!.live;
  late int _messagesSeen = widget.game.room!.chat.length;
  final _shouts = <Shout>[];
  Timer? _shoutTimer;
  final _bubbles = <String>[];
  final _timers = <Timer>{};

  @override
  void initState() {
    super.initState();
    widget.game.addListener(_changed);
  }

  @override
  void dispose() {
    widget.game.removeListener(_changed);
    _shoutTimer?.cancel();
    for (final t in _timers) {
      t.cancel();
    }
    super.dispose();
  }

  String _name(String slot) => widget.game.room!.at(slot)?.name ?? 'A player';

  void _changed() {
    final room = widget.game.room;
    final live = room?.game?.live;
    if (room == null || live == null || identical(live, _seen)) return;
    final mySlot = widget.game.me?.slot;
    for (final e in live.wins.entries) {
      if (_seen.wins.containsKey(e.key)) continue;
      final mine = e.value == mySlot;
      _shout((
        title: mine ? 'You got it!' : _name(e.value),
        detail: '${e.key.label}, ${e.key.points} points',
        color: mine ? win : teal,
        mine: mine,
        party: mine,
      ));
    }
    for (final e in live.blocked.entries) {
      if (_seen.blocked[e.key] == e.value) continue;
      final mine = e.key == mySlot;
      _shout((
        title: 'BOGEY!',
        detail: mine
            ? 'Tappu claim! Ticket malli choodu.'
            : '${_name(e.key)} tappu claim chesaru!',
        color: const Color(0xFFB3261E),
        mine: mine,
        party: false,
      ));
    }
    _seen = live;
    if (!_chatOpen) {
      for (final m in room.chat.skip(_messagesSeen)) {
        final text = '${m.slot == mySlot ? 'You' : _name(m.slot)}: ${m.text}';
        setState(() => _bubbles.add(text));
        _later(const Duration(seconds: 4), () => _bubbles.remove(text));
      }
    }
    _messagesSeen = room.chat.length;
  }

  void _later(Duration wait, VoidCallback work) {
    late final Timer timer;
    timer = Timer(wait, () {
      _timers.remove(timer);
      if (mounted) setState(work);
    });
    _timers.add(timer);
  }

  void _shout(Shout s) {
    setState(() => _shouts.add(s));
    _shoutTimer ??= Timer(const Duration(milliseconds: 2300), _nextShout);
  }

  void _nextShout() {
    setState(() => _shouts.removeAt(0));
    _shoutTimer = _shouts.isEmpty
        ? null
        : Timer(const Duration(milliseconds: 2300), _nextShout);
  }

  bool _tap(int ticket, int number) {
    final had = widget.game.stamped[ticket].contains(number);
    final ok = widget.game.stamp(ticket, number);
    platform.playSound(
      ok
          ? had
                ? 'lift'
                : 'stamp'
          : 'nope',
    );
    return ok;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: false,
    body: Backdrop(
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, space) => Stack(
            children: [
              space.maxWidth >= 860 ? _wide(space) : _narrow(),
              Positioned(
                left: 12,
                right: 60,
                bottom: 190,
                child: IgnorePointer(child: _bubbleStack()),
              ),
              if (_shouts.firstOrNull case final s? when s.mine)
                ..._showShout(s),
              if (_chatOpen) _chat(),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _narrow() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          children: [
            _bar(),
            _stage(),
            const SizedBox(height: 10),
            _players(),
            const SizedBox(height: 8),
            Expanded(child: _tickets()),
            const SizedBox(height: 4),
            _claims(),
          ],
        ),
      ),
    ),
  );

  Widget _wide(BoxConstraints space) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1120),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            _bar(),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 410,
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          _stage(),
                          const SizedBox(height: 16),
                          Raised(
                            child: NumberBoard(
                              called: widget.game.game!.live.called,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      children: [
                        _players(),
                        const SizedBox(height: 12),
                        Expanded(child: _tickets()),
                        _claims(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _bar() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        RoundButton(
          icon: Icons.arrow_back_rounded,
          label: 'Leave game',
          onPressed: widget.onLeave,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            widget.game.code,
            overflow: TextOverflow.ellipsis,
            style: display(17).copyWith(letterSpacing: 2),
          ),
        ),
        RoundButton(
          icon: _callerMuted
              ? Icons.voice_over_off_rounded
              : Icons.record_voice_over_rounded,
          label: _callerMuted
              ? 'Turn caller voice on'
              : 'Turn caller voice off',
          onPressed: () => setState(() {
            _callerMuted = !_callerMuted;
            platform.setCallerMuted(_callerMuted);
          }),
        ),
        RoundButton(
          icon: _muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
          label: _muted ? 'Turn sounds on' : 'Turn sounds off',
          onPressed: () => setState(() {
            _muted = !_muted;
            platform.setMuted(_muted);
          }),
        ),
        RoundButton(
          icon: Icons.chat_bubble_rounded,
          label: 'Open chat',
          onPressed: () => setState(() => _chatOpen = true),
        ),
      ],
    ),
  );

  Widget _stage() => Stage(
    game: widget.game,
    onBoard: () => showNumberBoard(
      context,
      widget.game,
      () => widget.game.game?.live.called ?? const [],
    ),
  );

  /// News about other players covers this strip, never the tickets.
  Widget _players() {
    final news = _shouts.firstOrNull;
    return Stack(
      children: [
        PlayersStrip(room: widget.game.room!, uid: widget.game.uid),
        if (news != null && !news.mine)
          Positioned.fill(
            child: TweenAnimationBuilder(
              key: ObjectKey(news),
              tween: Tween(begin: 0.6, end: 1.0),
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutBack,
              builder: (_, t, child) => Transform.scale(scale: t, child: child),
              child: Semantics(
                liveRegion: true,
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: news.color,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: cream, width: 2),
                  ),
                  child: FittedBox(
                    child: Row(
                      children: [
                        Text(news.title, style: sign(17, color: Colors.white)),
                        const SizedBox(width: 10),
                        Text(
                          news.detail,
                          style: display(17, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _tickets() {
    final tickets = widget.game.tickets;
    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            children: [
              for (var i = 0; i < tickets.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TicketCard(
                    ticket: tickets[i],
                    index: i,
                    serial: widget.game.code,
                    stamped: widget.game.stamped[i],
                    onTap: (n) => _tap(i, n),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _claims() => ClaimBar(
    live: widget.game.game!.live,
    mySlot: widget.game.me!.slot,
    nameOf: _name,
    claiming: widget.game.claiming,
    onClaim: widget.onClaim,
  );

  Widget _bubbleStack() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final text in _bubbles.reversed.take(3).toList().reversed)
        Container(
          margin: const EdgeInsets.only(top: 6),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: cream,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: Colors.black45,
                offset: Offset(0, 3),
                blurRadius: 6,
              ),
            ],
          ),
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: reading(15, color: ink),
          ),
        ),
    ],
  );

  List<Widget> _showShout(Shout s) => [
    if (s.party)
      Positioned.fill(
        child: Confetti(key: ObjectKey(s), seconds: 3, pieces: 70),
      ),
    Positioned.fill(
      child: IgnorePointer(
        child: Align(
          alignment: const Alignment(0, -0.1),
          child: TweenAnimationBuilder(
            key: ObjectKey(s),
            tween: Tween(begin: 0.4, end: 1.0),
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutBack,
            builder: (_, t, child) => Transform.scale(scale: t, child: child),
            child: Semantics(
              liveRegion: true,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 330),
                padding: const EdgeInsets.symmetric(
                  horizontal: 26,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: s.color,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cream, width: 3),
                  boxShadow: const [
                    BoxShadow(color: Colors.black54, blurRadius: 24),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      child: Text(
                        s.title,
                        style: sign(28, color: Colors.white),
                      ),
                    ),
                    Text(
                      s.detail,
                      textAlign: TextAlign.center,
                      style: display(18, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ];

  Widget _chat() {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Positioned.fill(
      child: GestureDetector(
        onTap: () => setState(() => _chatOpen = false),
        child: ColoredBox(
          color: Colors.black54,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: GestureDetector(
              onTap: () {},
              child: Padding(
                padding: EdgeInsets.only(bottom: keyboard),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 520,
                    maxHeight: keyboard > 0 ? 260 : 460,
                  ),
                  child: ChatPanel(
                    game: widget.game,
                    onSend: widget.onSay,
                    onClose: () => setState(() => _chatOpen = false),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
