import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// All 90 numbers. The called ones light up.
class NumberBoard extends StatelessWidget {
  const NumberBoard({super.key, required this.called});
  final List<int> called;

  @override
  Widget build(BuildContext context) {
    final out = called.toSet();
    return LayoutBuilder(
      builder: (_, space) {
        final cell = (space.maxWidth / 10).clamp(0.0, 46.0);
        return Semantics(
          label: 'Called numbers: ${called.join(', ')}',
          excludeSemantics: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var row = 0; row < 9; row++)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var n = row * 10 + 1; n <= row * 10 + 10; n++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        width: cell - 4,
                        height: cell - 4,
                        margin: const EdgeInsets.all(2),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: n == called.lastOrNull
                              ? const Color(0xFFFF5A4D)
                              : out.contains(n)
                              ? bulb
                              : const Color(0xFF3A1219),
                        ),
                        child: Text(
                          '$n',
                          textScaler: TextScaler.noScaling,
                          style: sign(
                            cell * 0.34,
                            color: out.contains(n)
                                ? ink
                                : const Color(0xFFC79A94),
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

Future<void> showNumberBoard(
  BuildContext context,
  Listenable changes,
  List<int> Function() called,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: board,
  constraints: const BoxConstraints(maxWidth: 480),
  builder: (context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: ListenableBuilder(
        listenable: changes,
        builder: (context, _) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${called().length} of 90 called',
                    style: display(20),
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: cream),
                ),
              ],
            ),
            const SizedBox(height: 8),
            NumberBoard(called: called()),
          ],
        ),
      ),
    ),
  ),
);
