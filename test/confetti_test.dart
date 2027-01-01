import 'package:flutter_test/flutter_test.dart';
import 'package:housefull/ui/confetti.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> show(WidgetTester tester, {required bool still}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: still),
          child: const Stack(children: [Positioned.fill(child: Confetti())]),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 3));
  }

  Finder paper() => find.descendant(
    of: find.byType(Confetti),
    matching: find.byType(CustomPaint),
  );

  testWidgets('confetti fills the screen and falls', (tester) async {
    await show(tester, still: false);
    expect(tester.getSize(paper()), const Size(800, 600));
    expect(paper(), paints..rect());
  });

  testWidgets('no confetti for people who turned animations off', (
    tester,
  ) async {
    await show(tester, still: true);
    expect(paper(), findsNothing);
  });
}
