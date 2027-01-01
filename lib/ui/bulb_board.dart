import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// A dark signboard with bulbs chasing around its edge.
class BulbBoard extends StatefulWidget {
  const BulbBoard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.fast = false,
  });

  final Widget child;
  final EdgeInsets padding;

  /// For big moments.
  final bool fast;

  @override
  State<BulbBoard> createState() => _BulbBoardState();
}

class _BulbBoardState extends State<BulbBoard> {
  final _step = ValueNotifier(0);
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(BulbBoard old) {
    super.didUpdateWidget(old);
    if (old.fast != widget.fast) _run();
  }

  void _run() {
    _timer?.cancel();
    if (MediaQuery.disableAnimationsOf(context)) return;
    _timer = Timer.periodic(
      Duration(milliseconds: widget.fast ? 130 : 420),
      (_) => _step.value++,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _step.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      Positioned.fill(
        child: RepaintBoundary(child: CustomPaint(painter: _Bulbs(_step))),
      ),
      Padding(padding: widget.padding, child: widget.child),
    ],
  );
}

class _Bulbs extends CustomPainter {
  _Bulbs(this.step) : super(repaint: step);
  final ValueNotifier<int> step;

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(16),
    );
    canvas.drawRRect(
      box.shift(const Offset(0, 5)),
      Paint()..color = const Color(0x99000000),
    );
    canvas.drawRRect(box, Paint()..color = const Color(0xFFC22A2A));
    canvas.drawRRect(box.deflate(12), Paint()..color = board);

    final path = (Path()..addRRect(box.deflate(6))).computeMetrics().first;
    // A multiple of three, so the chase has no seam.
    final count = max(3, (path.length / 15 / 3).round() * 3);
    final lit = Paint()..color = const Color(0xFFFFE9A3);
    final glow = Paint()
      ..color = bulb.withValues(alpha: 0.45)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    final dim = Paint()..color = const Color(0xFF8E4A1E);
    for (var i = 0; i < count; i++) {
      final at = path.getTangentForOffset(path.length * i / count)!.position;
      if ((i - step.value) % 3 != 0) {
        canvas.drawCircle(at, 5.5, glow);
        canvas.drawCircle(at, 3, lit);
      } else {
        canvas.drawCircle(at, 2.6, dim);
      }
    }
  }

  @override
  bool shouldRepaint(_Bulbs old) => false;
}
