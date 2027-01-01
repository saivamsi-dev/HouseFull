import 'package:flutter_test/flutter_test.dart';
import 'package:housefull/ui/keyboard_space.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late MediaQueryData seen;
  Future<ValueNotifier<double>> show(WidgetTester tester) async {
    final height = ValueNotifier(0.0);
    addTearDown(height.dispose);
    addTearDown(tester.view.reset);
    tester.view
      ..physicalSize = const Size(360, 724)
      ..devicePixelRatio = 1
      ..viewPadding = const FakeViewPadding(bottom: 20);
    await tester.pumpWidget(
      MaterialApp(
        builder: (_, child) => KeyboardSpace(height: height, child: child!),
        home: Builder(
          builder: (context) {
            seen = MediaQuery.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    return height;
  }

  testWidgets('screens learn the keyboard height and get it back', (
    tester,
  ) async {
    final height = await show(tester);
    height.value = 256;
    await tester.pump();
    expect(seen.viewInsets.bottom, 256);
    expect(seen.padding.bottom, 0);
    expect(seen.size, const Size(360, 724));
    height.value = 0;
    await tester.pump();
    expect(seen.viewInsets.bottom, 0);
    expect(seen.padding.bottom, 20);
  });

  testWidgets('a height below nothing never squeezes the screen', (
    tester,
  ) async {
    await show(tester);
    // What the phone in the bug report had after its keyboard closed.
    tester.view
      ..viewInsets = const FakeViewPadding(bottom: -256)
      ..padding = const FakeViewPadding(bottom: 276);
    await tester.pump();
    expect(seen.viewInsets.bottom, 0);
    expect(seen.padding.bottom, 20);
  });
}
