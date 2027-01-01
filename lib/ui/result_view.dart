import 'package:material_ui/material_ui.dart';

import '../engine/tambola.dart';
import '../services/game_controller.dart';
import '../services/room_service.dart';
import '../theme.dart';
import 'bulb_board.dart';
import 'common.dart';
import 'confetti.dart';

class ResultView extends StatelessWidget {
  const ResultView({
    super.key,
    required this.game,
    required this.onPlayAgain,
    required this.onLeave,
  });

  final GameController game;
  final VoidCallback onPlayAgain;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final room = game.room!;
    final live = game.game!.live;
    final winner = room.at(live.wins[Prize.house]);
    final mine = winner?.uid == game.uid;
    final players = [
      for (final p in room.players)
        if (game.game!.tickets.containsKey(p.slot)) p,
    ]..sort((a, b) => live.points(b.slot).compareTo(live.points(a.slot)));
    return Stack(
      children: [
        PageFrame(
          children: [
            TweenAnimationBuilder(
              tween: Tween(begin: 0.5, end: 1.0),
              duration: const Duration(milliseconds: 700),
              curve: Curves.elasticOut,
              builder: (_, t, child) => Transform.scale(scale: t, child: child),
              child: BulbBoard(
                fast: true,
                padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
                child: Column(
                  children: [
                    FittedBox(
                      child: Text(
                        winner == null ? 'SHOW OVER' : 'HOUSE FULL!',
                        style: sign(44, color: bulb),
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (winner != null) ...[
                      Avatar(name: winner.name, photo: winner.photo, size: 72),
                      const SizedBox(height: 6),
                    ],
                    Text(
                      winner == null
                          ? 'Evaru House Full kottaledu!'
                          : mine
                          ? 'Nuvve hero! Theatre motham whistles!'
                          : '${winner.name} theatre motham konesaru!',
                      textAlign: TextAlign.center,
                      style: display(20),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            if (game.isHost)
              ChunkyButton(
                label: 'Play again',
                icon: Icons.replay_rounded,
                onPressed: onPlayAgain,
              )
            else
              Text(
                '${room.host?.name ?? 'The host'} can start the next show',
                textAlign: TextAlign.center,
                style: reading(16, color: cream),
              ),
            const SizedBox(height: 14),
            Raised(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Column(
                children: [
                  for (var i = 0; i < players.length; i++)
                    _row(i, players[i], live, players),
                ],
              ),
            ),
            const SizedBox(height: 4),
            TextButton(onPressed: onLeave, child: const Text('Go home')),
          ],
        ),
        if (winner != null) const Positioned.fill(child: Confetti()),
      ],
    );
  }

  Widget _row(int i, Player p, Live live, List<Player> all) {
    final points = live.points(p.slot);
    // Equal points share a place.
    final place = 1 + all.where((o) => live.points(o.slot) > points).length;
    final prizes = [
      for (final e in live.wins.entries)
        if (e.value == p.slot) e.key.label,
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              '$place',
              style: sign(18, color: place == 1 && points > 0 ? bulb : soft),
            ),
          ),
          Avatar(name: p.name, photo: p.photo, size: 38),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.uid == game.uid ? '${p.name} (you)' : p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: display(17),
                ),
                Text(
                  prizes.isEmpty
                      ? 'Popcorn tinadaniki vacharu'
                      : prizes.join(', '),
                  style: reading(14),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text('$points', style: sign(22, color: bulb)),
        ],
      ),
    );
  }
}
