import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../platform/platform.dart' as platform;
import '../services/game_controller.dart';
import '../services/room_service.dart';
import '../theme.dart';
import 'common.dart';

class LobbyView extends StatelessWidget {
  const LobbyView({
    super.key,
    required this.game,
    required this.onLeave,
    required this.onStart,
    required this.onSpeed,
    required this.onTickets,
  });

  final GameController game;
  final VoidCallback onLeave;
  final VoidCallback onStart;
  final ValueChanged<int> onSpeed;
  final ValueChanged<int> onTickets;

  String get _link => Uri.base.resolve('/r/${game.code}').toString();

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: _link));
    if (context.mounted) showNote(context, 'Link copied');
  }

  Future<void> _share(BuildContext context) async {
    final shared = await platform.share(
      'Tambola aadudam randi! HouseFull room code: ${game.code}',
      _link,
    );
    if (!shared && context.mounted) await _copy(context);
  }

  @override
  Widget build(BuildContext context) {
    final room = game.room!;
    final ready = room.connected.length;
    return PageFrame(
      children: [
        Text('Call your gang', textAlign: TextAlign.center, style: display(26)),
        const SizedBox(height: 8),
        _ticket(context, room),
        const SizedBox(height: 14),
        Raised(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _choice(
                'Tickets each',
                const {1: '1', 2: '2', 3: '3'},
                room.ticketsEach,
                onTickets,
              ),
              const SizedBox(height: 8),
              _choice(
                'Number speed',
                const {10: 'Slow', 7: 'Normal', 5: 'Fast'},
                room.seconds,
                onSpeed,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (game.isHost)
          ChunkyButton(
            label: ready >= 2
                ? 'Start show with $ready players'
                : 'Waiting for a friend',
            icon: ready >= 2 ? Icons.play_arrow_rounded : null,
            onPressed: ready >= 2 ? onStart : null,
          )
        else
          Text(
            'Waiting for ${room.host?.name ?? 'the host'} to start the show',
            textAlign: TextAlign.center,
            style: reading(17, color: cream),
          ),
        const SizedBox(height: 14),
        Raised(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$ready of $maxPlayers seats taken', style: display(16)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [for (final p in room.players) _player(p, room)],
              ),
            ],
          ),
        ),
        TextButton(onPressed: onLeave, child: const Text('Leave room')),
      ],
    );
  }

  Widget _ticket(BuildContext context, Room room) => Container(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
    decoration: BoxDecoration(
      color: papers[0],
      borderRadius: BorderRadius.circular(6),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'ROOM CODE',
          textAlign: TextAlign.center,
          style: display(14, color: ink),
        ),
        Semantics(
          label: 'Room code ${room.code.split('').join(' ')}',
          excludeSemantics: true,
          child: FittedBox(
            child: Text(
              room.code,
              style: sign(46, color: ink).copyWith(letterSpacing: 5),
            ),
          ),
        ),
        const SizedBox(height: 8),
        ChunkyButton(
          label: 'Share link',
          icon: Icons.share_rounded,
          color: curtain,
          textColor: Colors.white,
          onPressed: () => _share(context),
        ),
        TextButton.icon(
          onPressed: () => _copy(context),
          style: TextButton.styleFrom(foregroundColor: ink),
          icon: const Icon(Icons.copy_rounded, size: 20),
          label: const Text('Copy link'),
        ),
      ],
    ),
  );

  /// The host chooses. Everyone else sees the choice.
  Widget _choice(
    String title,
    Map<int, String> options,
    int chosen,
    ValueChanged<int> onChoose,
  ) => Row(
    children: [
      Expanded(child: Text(title, style: display(16))),
      for (final e in options.entries)
        Padding(
          padding: const EdgeInsets.only(left: 6),
          child: Semantics(
            button: true,
            selected: e.key == chosen,
            child: Material(
              color: e.key == chosen ? bulb : const Color(0xFF3A1219),
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: game.isHost && e.key != chosen
                    ? () {
                        platform.playSound('tap');
                        onChoose(e.key);
                      }
                    : null,
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 46,
                    minHeight: 44,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  alignment: Alignment.center,
                  child: Text(
                    e.value,
                    style: display(15, color: e.key == chosen ? ink : soft),
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );

  Widget _player(Player p, Room room) => Container(
    padding: const EdgeInsets.fromLTRB(5, 4, 12, 4),
    decoration: BoxDecoration(
      color: curtain,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Avatar(name: p.name, photo: p.photo, size: 34),
        const SizedBox(width: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 190),
          child: Text(
            [
              p.uid == game.uid ? 'You' : p.name,
              if (p.slot == room.hostSlot) 'host',
              if (!p.connected) 'offline',
            ].join(', '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: display(15),
          ),
        ),
      ],
    ),
  );
}
