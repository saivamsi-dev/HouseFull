import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:housefull/engine/tambola.dart';
import 'package:housefull/ui/claim_bar.dart';
import 'package:housefull/ui/name_form.dart';
import 'package:housefull/ui/ticket_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  void phone(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('the name screen fits a small phone', (tester) async {
    phone(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: NameScreen(initial: 'Sai Ravi Kumar Rao', onSave: (_) async {}),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping a ticket stamps called numbers', (tester) async {
    phone(tester);
    final ticket = Ticket.random(Random(4));
    final called = ticket.numbers.first;
    final tapped = <int>[];
    final stamped = <int>{};
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (_, setState) => Scaffold(
            body: TicketCard(
              ticket: ticket,
              index: 0,
              stamped: stamped,
              onTap: (n) {
                tapped.add(n);
                if (n != called) return false;
                setState(() => stamped.add(n));
                return true;
              },
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('$called'));
    await tester.tap(find.text('${ticket.numbers.last}'));
    await tester.pumpAndSettle();
    expect(tapped, [called, ticket.numbers.last]);
    expect(find.bySemanticsLabel('$called, stamped'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('won prizes and bogeys cannot be claimed', (tester) async {
    phone(tester);
    final claimed = <Prize>[];
    Future<void> show(Live live) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ClaimBar(
            live: live,
            mySlot: 'p0',
            nameOf: (_) => 'Venkata Subrahmanyam Garu',
            claiming: null,
            onClaim: claimed.add,
          ),
        ),
      ),
    );
    await show(const Live(called: [1], wins: {Prize.top: 'p1'}));
    await tester.tap(find.text('Top Line'));
    await tester.tap(find.text('House Full'));
    expect(claimed, [Prize.house]);
    await show(const Live(called: [1], blocked: {'p0': 4}));
    await tester.tap(find.text('House Full'));
    expect(claimed, [Prize.house]);
    expect(find.textContaining('Wait for 3 more numbers'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
