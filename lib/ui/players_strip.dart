import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../services/room_service.dart';
import '../theme.dart';
import 'common.dart';

/// Everyone playing: you, then whoever is closest to House Full.
class PlayersStrip extends StatelessWidget {
  const PlayersStrip({super.key, required this.room, required this.uid});
  final Room room;
  final String uid;

  @override
  Widget build(BuildContext context) {
    final game = room.game!;
    final out = game.live.called.toSet();
    final all =
        [
          for (final p in room.players)
            if (game.tickets[p.slot] case final tickets?)
              (p, tickets.map((t) => t.leftForHouse(out)).reduce(min)),
        ]..sort((a, b) {
          if (a.$1.uid == uid) return -1;
          if (b.$1.uid == uid) return 1;
          return a.$2.compareTo(b.$2);
        });
    return SizedBox(
      height: 50,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: all.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) => _chip(all[i].$1, all[i].$2),
      ),
    );
  }

  Widget _chip(Player p, int left) {
    final hot = left <= 3;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.fromLTRB(5, 4, 12, 4),
      decoration: BoxDecoration(
        color: hot ? const Color(0xFFB3261E) : board.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: p.uid == uid ? bulb : Colors.transparent,
          width: 2,
        ),
      ),
      child: Opacity(
        opacity: p.connected ? 1 : 0.6,
        child: Row(
          children: [
            Avatar(name: p.name, photo: p.photo, size: 36),
            const SizedBox(width: 8),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 90),
                  child: Text(
                    p.uid == uid ? 'You' : p.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: display(14).copyWith(height: 1.1),
                  ),
                ),
                Text(
                  p.connected ? '$left to go' : 'Offline',
                  style: reading(
                    13,
                    color: hot ? Colors.white : soft,
                  ).copyWith(height: 1.1),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
