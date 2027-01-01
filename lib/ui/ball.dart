import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// A numbered Tambola ball.
class Ball extends StatelessWidget {
  const Ball(this.number, {super.key, required this.size});
  final int number;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = ballColor(number);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.4, -0.5),
          radius: 0.95,
          colors: [lighter(color, 0.5), color, darker(color)],
          stops: const [0, 0.5, 1],
        ),
      ),
      child: Container(
        width: size * 0.66,
        height: size * 0.66,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: Color(0xFFFFFDF5),
          shape: BoxShape.circle,
        ),
        child: Text(
          '$number',
          textScaler: TextScaler.noScaling,
          style: sign(size * 0.33, color: ink),
        ),
      ),
    );
  }
}

/// The latest ball. Each new number drops in, rolls and settles.
class DroppingBall extends StatelessWidget {
  const DroppingBall(this.number, {super.key, required this.size});
  final int number;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ball = Ball(number, size: size);
    if (MediaQuery.disableAnimationsOf(context)) return ball;
    return TweenAnimationBuilder(
      key: ValueKey(number),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 900),
      builder: (_, t, child) {
        final fall = Curves.bounceOut.transform(t);
        final roll = Curves.easeOutCubic.transform(t);
        return Opacity(
          opacity: (t * 6).clamp(0, 1),
          child: Transform.translate(
            offset: Offset(0, -size * 1.1 * (1 - fall)),
            child: Transform.rotate(angle: -2 * pi * (1 - roll), child: child),
          ),
        );
      },
      child: ball,
    );
  }
}

/// A ring that fills until the next number.
class CountdownRing extends StatefulWidget {
  const CountdownRing({
    super.key,
    required this.progress,
    required this.size,
    required this.child,
  });

  final double Function() progress;
  final double size;
  final Widget child;

  @override
  State<CountdownRing> createState() => _CountdownRingState();
}

class _CountdownRingState extends State<CountdownRing>
    with SingleTickerProviderStateMixin {
  final _value = ValueNotifier(0.0);
  late final Ticker _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) => _value.value = widget.progress())..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _Ring(_value),
      child: SizedBox.square(
        dimension: widget.size,
        child: Center(child: widget.child),
      ),
    ),
  );
}

class _Ring extends CustomPainter {
  _Ring(this.value) : super(repaint: value);
  final ValueNotifier<double> value;

  @override
  void paint(Canvas canvas, Size size) {
    final circle = (Offset.zero & size).deflate(3);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5;
    canvas.drawArc(
      circle,
      0,
      2 * pi,
      false,
      paint..color = const Color(0xFF4B2026),
    );
    canvas.drawArc(
      circle,
      -pi / 2,
      2 * pi * value.value,
      false,
      paint..color = value.value > 0.8 ? const Color(0xFFFF5A4D) : bulb,
    );
  }

  @override
  bool shouldRepaint(_Ring old) => false;
}
