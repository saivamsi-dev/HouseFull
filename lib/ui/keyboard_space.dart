import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Tells the screens below how much of them the phone's keyboard covers.
///
/// The keyboard lies over the page (see web/housefull.js), so the page keeps its
/// size and Flutter does not notice the keyboard by itself.
class KeyboardSpace extends StatefulWidget {
  const KeyboardSpace({super.key, required this.height, required this.child});

  final ValueNotifier<double> height;
  final Widget child;

  @override
  State<KeyboardSpace> createState() => _KeyboardSpaceState();
}

class _KeyboardSpaceState extends State<KeyboardSpace> {
  @override
  void initState() {
    super.initState();
    widget.height.addListener(_changed);
  }

  @override
  void dispose() {
    widget.height.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    setState(() {});
    if (widget.height.value == 0) return;
    // Bring the box being typed in above the keyboard.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      BuildContext? field;
      FocusManager.instance.primaryFocus?.context?.visitAncestorElements((e) {
        if (e.widget is TextField) field = e;
        return field == null;
      });
      if (field == null) return;
      Scrollable.ensureVisible(
        field!,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // Flutter can report less than nothing just after a keyboard closes.
    final bottom = max(0.0, max(widget.height.value, media.viewInsets.bottom));
    return MediaQuery(
      data: media.copyWith(
        viewInsets: media.viewInsets.copyWith(bottom: bottom),
        padding: media.padding.copyWith(
          bottom: max(0.0, media.viewPadding.bottom - bottom),
        ),
      ),
      child: widget.child,
    );
  }
}
