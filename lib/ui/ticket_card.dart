import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../engine/tambola.dart';
import '../theme.dart';

/// A Tambola ticket printed on old cinema ticket paper.
class TicketCard extends StatelessWidget {
  const TicketCard({
    super.key,
    required this.ticket,
    required this.index,
    required this.stamped,
    required this.onTap,
    this.serial = '',
  });

  final Ticket ticket;
  final int index;
  final Set<int> stamped;
  final String serial;

  /// Returns false when the number has not been called.
  final bool Function(int number) onTap;

  @override
  Widget build(BuildContext context) {
    final paper = papers[index % papers.length];
    final line = BorderSide(color: ink.withValues(alpha: 0.35));
    return ClipPath(
      clipper: const _Perforated(),
      child: Container(
        color: paper,
        padding: const EdgeInsets.fromLTRB(11, 4, 11, 9),
        child: LayoutBuilder(
          builder: (context, space) {
            final width = space.maxWidth / 9;
            final height = (width * 1.1).clamp(40.0, 56.0);
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      classes[index % classes.length],
                      style: display(14, color: ink),
                    ),
                    const Spacer(),
                    Text(
                      'No. $serial-${index + 1}',
                      style: reading(13, color: ink),
                    ),
                  ],
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.35),
                    border: Border(top: line, left: line),
                  ),
                  child: Column(
                    children: [
                      for (final row in ticket.rows)
                        Row(
                          children: [
                            for (final n in row)
                              Container(
                                width: width - 0.12,
                                height: height,
                                decoration: BoxDecoration(
                                  border: Border(right: line, bottom: line),
                                  color: n == 0
                                      ? ink.withValues(alpha: 0.1)
                                      : null,
                                ),
                                child: n == 0
                                    ? null
                                    : _Number(
                                        n,
                                        stamped: stamped.contains(n),
                                        onTap: () => onTap(n),
                                      ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Number extends StatefulWidget {
  const _Number(this.number, {required this.stamped, required this.onTap});
  final int number;
  final bool stamped;
  final bool Function() onTap;

  @override
  State<_Number> createState() => _NumberState();
}

class _NumberState extends State<_Number> with SingleTickerProviderStateMixin {
  late final _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: widget.stamped,
    label: '${widget.number}${widget.stamped ? ', stamped' : ''}',
    excludeSemantics: true,
    child: InkWell(
      onTap: () {
        if (!widget.onTap()) _shake.forward(from: 0);
      },
      child: AnimatedBuilder(
        animation: _shake,
        builder: (_, child) => Transform.translate(
          offset: Offset(
            sin(_shake.value * pi * 5) * 4 * (1 - _shake.value),
            0,
          ),
          child: child,
        ),
        child: LayoutBuilder(
          builder: (_, space) {
            final size = min(space.maxWidth, space.maxHeight);
            return Stack(
              alignment: Alignment.center,
              children: [
                if (widget.stamped)
                  TweenAnimationBuilder(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutBack,
                    builder: (_, t, child) => Opacity(
                      opacity: t.clamp(0, 1),
                      child: Transform.scale(
                        scale: 1.9 - 0.9 * t,
                        child: child,
                      ),
                    ),
                    child: CustomPaint(
                      painter: _Stamp(widget.number),
                      size: Size.square(size * 0.94),
                    ),
                  ),
                Text(
                  '${widget.number}',
                  textScaler: TextScaler.noScaling,
                  style: sign(
                    size * 0.42,
                    color: widget.stamped ? Colors.white : ink,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

/// A rubber stamp: an inked disc with a worn, slightly turned rim.
class _Stamp extends CustomPainter {
  const _Stamp(this.seed);
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2;
    canvas.drawCircle(center, r * 0.84, Paint()..color = stampInk);
    final rim = Paint()
      ..color = stampInk
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.1;
    for (var i = 0; i < 5; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r * 0.96),
        seed * 0.7 + i * 2 * pi / 5,
        1.05,
        false,
        rim,
      );
    }
  }

  @override
  bool shouldRepaint(_Stamp old) => old.seed != seed;
}

/// Half-round bites along both short edges, where the ticket was torn off.
class _Perforated extends CustomClipper<Path> {
  const _Perforated();

  @override
  Path getClip(Size size) {
    const r = 3.5;
    final bites = Path();
    final count = (size.height / 12).floor();
    final gap = size.height / count;
    for (var i = 0; i < count; i++) {
      final y = gap * (i + 0.5);
      bites
        ..addOval(Rect.fromCircle(center: Offset(0, y), radius: r))
        ..addOval(Rect.fromCircle(center: Offset(size.width, y), radius: r));
    }
    return Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      bites,
    );
  }

  @override
  bool shouldReclip(_Perforated old) => false;
}
