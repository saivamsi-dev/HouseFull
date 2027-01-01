import 'package:material_ui/material_ui.dart';

import '../engine/calls.dart';
import '../services/game_controller.dart';
import '../theme.dart';
import 'ball.dart';
import 'bulb_board.dart';

/// The signboard with the latest ball, its funny line and the last few numbers.
class Stage extends StatelessWidget {
  const Stage({super.key, required this.game, required this.onBoard});
  final GameController game;
  final VoidCallback onBoard;

  @override
  Widget build(BuildContext context) {
    final called = game.game!.live.called;
    final number = called.lastOrNull;
    final line = number == null
        ? 'Show start avutondi, ticket ready ga pettuko!'
        : called.length == 90
        ? 'Anni ayipoyay! Claim cheyandi, last chance!'
        : calls[number - 1].$1;
    final recent = called.reversed.skip(1).take(4).toList();
    return BulbBoard(
      padding: const EdgeInsets.fromLTRB(22, 20, 20, 18),
      child: Row(
        children: [
          CountdownRing(
            size: 104,
            progress: () => game.game == null ? 0 : game.untilNext,
            child: number == null
                ? const Icon(Icons.theaters_rounded, color: bulb, size: 44)
                : DroppingBall(number, size: 86),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 62,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      layoutBuilder: (child, old) => Stack(
                        alignment: Alignment.centerLeft,
                        children: [...old, ?child],
                      ),
                      child: Semantics(
                        key: ValueKey(line),
                        liveRegion: true,
                        label: '${number ?? ''} $line',
                        excludeSemantics: true,
                        child: Text(
                          line,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: display(17).copyWith(height: 1.15),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 30,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            children: [
                              for (final n in recent)
                                Padding(
                                  padding: const EdgeInsets.only(right: 4),
                                  child: Ball(n, size: 30),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: onBoard,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        minimumSize: const Size(44, 40),
                      ),
                      icon: const Icon(Icons.grid_view_rounded, size: 18),
                      label: Text('${called.length}/90'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
