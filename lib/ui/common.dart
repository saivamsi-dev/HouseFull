import 'package:material_ui/material_ui.dart';

import '../platform/platform.dart' as platform;
import '../theme.dart';
import 'bulb_board.dart';

/// A centred, phone-width page that scrolls when the screen is short.
class PageFrame extends StatelessWidget {
  const PageFrame({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Backdrop(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The theatre's red curtain, lit from above.
class Backdrop extends StatelessWidget {
  const Backdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      const Positioned.fill(
        child: RepaintBoundary(child: CustomPaint(painter: _Curtain())),
      ),
      Positioned.fill(child: child),
    ],
  );
}

class _Curtain extends CustomPainter {
  const _Curtain();

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas.drawRect(
      all,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF8A1129), Color(0xFF6B0B1F), Color(0xFF560818)],
          stops: [0, 0.55, 1],
          tileMode: TileMode.mirror,
        ).createShader(const Rect.fromLTWH(0, 0, 34, 1)),
    );
    canvas.drawRect(
      all,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x1AFFD34E), Color(0x332A0A10), Color(0xB31D0509)],
          stops: [0, 0.35, 1],
        ).createShader(all),
    );
  }

  @override
  bool shouldRepaint(_Curtain old) => false;
}

/// A dark painted panel.
class Raised extends StatelessWidget {
  const Raised({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: board.withValues(alpha: 0.82),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: bulb.withValues(alpha: 0.35), width: 1.5),
    ),
    child: child,
  );
}

/// The main button. It sinks into its lower edge while pressed.
class ChunkyButton extends StatefulWidget {
  const ChunkyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = bulb,
    this.textColor = ink,
  });

  /// A quieter version for the second choice on a screen.
  const ChunkyButton.quiet({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  }) : color = teal,
       textColor = Colors.white;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final Color textColor;

  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  bool _down = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final on = widget.onPressed != null;
    final color = on ? widget.color : const Color(0xFF5E2833);
    final text = on ? widget.textColor : soft;
    final sunk = _down && on;
    return Semantics(
      button: true,
      enabled: on,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          transform: Matrix4.translationValues(0, sunk ? 5 : 0, 0),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _focused ? Colors.white : Colors.transparent,
              width: 2.5,
            ),
            boxShadow: [
              BoxShadow(
                color: darker(color, 0.45),
                offset: Offset(0, sunk ? 1 : 6),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: on
                  ? () {
                      platform.playSound('tap');
                      widget.onPressed!();
                    }
                  : null,
              onHighlightChanged: (v) => setState(() => _down = v),
              onFocusChange: (v) => setState(() => _focused = v),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, color: text, size: 24),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          widget.label,
                          textAlign: TextAlign.center,
                          style: display(18, color: text),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A round icon button that always has a spoken label.
class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color = board,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: () {
      platform.playSound('tap');
      onPressed();
    },
    tooltip: label,
    icon: Icon(icon, size: 23, color: cream),
    style: IconButton.styleFrom(
      backgroundColor: color,
      minimumSize: const Size(46, 46),
    ),
  );
}

/// The board outside the theatre.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    label: 'HouseFull',
    excludeSemantics: true,
    child: Center(
      child: BulbBoard(
        padding: const EdgeInsets.fromLTRB(30, 22, 30, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('TAMBOLA TALKIES', style: display(13, color: soft)),
            FittedBox(
              child: Text('HOUSE', style: sign(44, color: bulb)),
            ),
            FittedBox(
              child: Text(
                'FULL',
                style: sign(
                  62,
                  color: const Color(0xFFFF5A4D),
                ).copyWith(height: 1),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    required this.name,
    required this.photo,
    this.size = 40,
  });

  final String name;
  final String photo;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initial = Container(
      color: _colors[name.hashCode % _colors.length],
      alignment: Alignment.center,
      child: Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: display(size * 0.5, color: Colors.white),
      ),
    );
    return SizedBox.square(
      dimension: size,
      child: ClipOval(
        child: photo.isEmpty
            ? initial
            : Image.network(
                photo,
                fit: BoxFit.cover,
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                errorBuilder: (_, _, _) => initial,
              ),
      ),
    );
  }

  static final _colors = [for (var n = 1; n < 90; n += 10) ballColor(n)];
}

class Loading extends StatelessWidget {
  const Loading({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Backdrop(child: Center(child: CircularProgressIndicator())),
  );
}

/// Shows a short message, [above] the buttons at the bottom of the screen.
void showNote(BuildContext context, String text, {double above = 12}) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        duration: const Duration(seconds: 3),
        margin: EdgeInsets.fromLTRB(12, 0, 12, above),
      ),
    );
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String yes,
  required String no,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(yes),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(no),
          ),
        ],
      ),
    ) ??
    false;
