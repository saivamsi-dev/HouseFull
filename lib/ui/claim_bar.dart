import 'package:material_ui/material_ui.dart';

import '../engine/tambola.dart';
import '../theme.dart';

/// Room to leave for the bar, so that nothing covers its buttons.
const claimBarHeight = 150.0;

/// The six prizes. Press one to claim it.
class ClaimBar extends StatelessWidget {
  const ClaimBar({
    super.key,
    required this.live,
    required this.mySlot,
    required this.nameOf,
    required this.claiming,
    required this.onClaim,
  });

  final Live live;
  final String mySlot;
  final String Function(String slot) nameOf;
  final Prize? claiming;
  final ValueChanged<Prize> onClaim;

  @override
  Widget build(BuildContext context) {
    final wait = live.waitFor(mySlot);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          wait > 0
              ? 'Bogey! Wait for $wait more number${wait == 1 ? '' : 's'}'
              : 'Got one? Press it before anyone else!',
          style: display(15, color: wait > 0 ? const Color(0xFFFFB3A8) : cream),
        ),
        const SizedBox(height: 4),
        for (final row in const [
          [Prize.early5, Prize.corners, Prize.top],
          [Prize.middle, Prize.bottom, Prize.house],
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                for (final prize in row) ...[
                  if (prize != row.first) const SizedBox(width: 8),
                  Expanded(child: _prize(prize, wait > 0)),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _prize(Prize prize, bool blocked) {
    final winner = live.wins[prize];
    final mine = winner == mySlot;
    final house = prize == Prize.house;
    final open = winner == null && !blocked && claiming == null;
    final color = mine
        ? win
        : winner != null || blocked
        ? const Color(0xFF3A1219)
        : house
        ? const Color(0xFFFF5A4D)
        : bulb;
    final text = mine
        ? Colors.white
        : winner != null || blocked
        ? soft
        : ink;
    final below = claiming == prize
        ? 'Checking…'
        : mine
        ? 'You won!'
        : winner != null
        ? nameOf(winner)
        : '${prize.points} points';
    return Semantics(
      button: true,
      enabled: open,
      child: Material(
        color: color,
        elevation: open ? 3 : 0,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: open ? () => onClaim(prize) : null,
          child: SizedBox(
            height: 50,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FittedBox(
                    child: Text(
                      prize.label,
                      maxLines: 1,
                      style: display(16, color: text).copyWith(
                        height: 1.1,
                        decoration: winner != null && !mine
                            ? TextDecoration.lineThrough
                            : null,
                        decorationColor: soft,
                      ),
                    ),
                  ),
                  Text(
                    below,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: reading(13, color: text).copyWith(height: 1.1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
