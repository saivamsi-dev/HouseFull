import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Torn ticket paper and marigold petals, thrown at the screen like on a
/// first-day first-show.
class Confetti extends StatefulWidget {
  const Confetti({super.key, this.seconds = 7, this.pieces = 130});
  final int seconds;
  final int pieces;

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  late final _time = AnimationController(
    vsync: this,
    duration: Duration(seconds: widget.seconds),
  )..forward();

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? const SizedBox.shrink()
      : IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _Paper(_time, widget.seconds, widget.pieces),
              size: Size.infinite,
            ),
          ),
        );
}

class _Paper extends CustomPainter {
  _Paper(this.time, this.seconds, this.pieces) : super(repaint: time);
  final Animation<double> time;
  final int seconds;
  final int pieces;

  static const _colors = [
    ...papers,
    bulb,
    Color(0xFFFF8A1F),
    Color(0xFFFF5A4D),
    Color(0xFF3FC9C1),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (time.value == 1) return;
    final random = Random(3);
    final now = time.value * seconds;
    for (var i = 0; i < pieces; i++) {
      final start = random.nextDouble() * seconds * 0.45;
      final x = random.nextDouble();
      final speed = 0.28 + random.nextDouble() * 0.3;
      final sway = random.nextDouble() * 2 * pi;
      final side = 6 + random.nextDouble() * 7;
      final petal = random.nextBool();
      final color = _colors[random.nextInt(_colors.length)];
      final t = now - start;
      if (t < 0) continue;
      final y = -20 + t * speed * size.height;
      if (y > size.height + 20) continue;
      canvas
        ..save()
        ..translate(x * size.width + sin(t * 2 + sway) * 22, y)
        ..rotate(t * 2.5 + sway)
        ..scale(1, cos(t * 5 + sway));
      final paint = Paint()..color = color;
      final shape = Rect.fromCenter(
        center: Offset.zero,
        width: side,
        height: side * 1.5,
      );
      petal ? canvas.drawOval(shape, paint) : canvas.drawRect(shape, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Paper old) => false;
}
