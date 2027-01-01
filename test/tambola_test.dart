import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:housefull/engine/calls.dart';
import 'package:housefull/engine/tambola.dart';

final ticket = Ticket.parse(
  '1,0,20,0,40,0,60,0,80,'
  '0,11,0,31,0,51,0,71,81,'
  '3,0,22,0,42,0,62,0,90',
);

Live live(Iterable<int> called) => Live(called: called.toList());

void main() {
  test('every ticket follows the rules', () {
    final random = Random(1);
    for (var i = 0; i < 3000; i++) {
      final t = Ticket.random(random);
      expect(t.numbers.toSet().length, 15);
      for (final row in t.rows) {
        expect(row.where((n) => n != 0).length, 5);
      }
      for (var c = 0; c < 9; c++) {
        final column = [
          for (final row in t.rows)
            if (row[c] != 0) row[c],
        ];
        expect(column, isNotEmpty);
        expect(column, [...column]..sort());
        for (final n in column) {
          expect(n == 90 ? 8 : n ~/ 10, c);
        }
      }
      expect(Ticket.parse('$t').rows, t.rows);
    }
  });

  test('each prize needs its own numbers', () {
    expect(ticket.has(Prize.early5, {1, 11, 22, 51}), isFalse);
    expect(ticket.has(Prize.early5, {1, 11, 22, 51, 90}), isTrue);
    expect(ticket.has(Prize.corners, {1, 80, 3}), isFalse);
    expect(ticket.has(Prize.corners, {1, 80, 3, 90}), isTrue);
    expect(ticket.has(Prize.top, {1, 20, 40, 60, 80}), isTrue);
    expect(ticket.has(Prize.middle, {11, 31, 51, 71, 81}), isTrue);
    expect(ticket.has(Prize.bottom, {3, 22, 42, 62, 90}), isTrue);
    expect(ticket.has(Prize.house, ticket.numbers.toSet()), isTrue);
    expect(ticket.has(Prize.house, ticket.numbers.skip(1).toSet()), isFalse);
  });

  test('the first correct claim wins, and the second is told so', () {
    const top = {1, 20, 40, 60, 80};
    final (first, after) = live(top).claim(Prize.top, 'p0', [ticket], [top]);
    expect(first, ClaimResult.won);
    expect(after.wins, {Prize.top: 'p0'});
    expect(after.points('p0'), 15);
    final (second, same) = after.claim(Prize.top, 'p1', [ticket], [top]);
    expect(second, ClaimResult.taken);
    expect(same.blocked, isEmpty);
  });

  test('a wrong claim blocks for three numbers', () {
    var (result, l) = live([1, 20]).claim(Prize.top, 'p0', [ticket], [{}]);
    expect(result, ClaimResult.bogey);
    for (var wait = 3; wait > 0; wait--) {
      expect(l.waitFor('p0'), wait);
      expect(l.claim(Prize.top, 'p0', [ticket], [{}]).$1, ClaimResult.blocked);
      l = l.call(Random(wait));
    }
    expect(l.waitFor('p0'), 0);
    expect(l.waitFor('p1'), 0);
  });

  test('stamps count only once the number is called', () {
    const top = {1, 20, 40, 60, 80};
    expect(
      live([1, 20]).claim(Prize.top, 'p0', [ticket], [top]).$1,
      ClaimResult.bogey,
    );
    expect(
      live(top).claim(Prize.top, 'p0', [ticket], [{}]).$1,
      ClaimResult.notStamped,
    );
  });

  test('numbers spread over two tickets do not count', () {
    final other = Ticket.random(Random(5));
    expect(
      live([1, 20, 40, 60, 80])
          .claim(
            Prize.top,
            'p0',
            [ticket, other],
            [
              {1, 20, 40},
              {60, 80},
            ],
          )
          .$1,
      ClaimResult.notStamped,
    );
  });

  test('House Full ends the game', () {
    final all = ticket.numbers.toSet();
    final (_, l) = live(all).claim(Prize.house, 'p0', [ticket], [all]);
    expect(l.over, isTrue);
    expect(l.call(Random(1)).called.length, 15);
    expect(l.claim(Prize.top, 'p0', [ticket], [all]).$1, ClaimResult.over);
  });

  test('all 90 numbers come once, then the game ends', () {
    var l = live([]);
    for (var i = 0; i < 90; i++) {
      l = l.call(Random(i));
      expect(l.over, isFalse);
    }
    expect(l.called.toSet().length, 90);
    expect(l.call(Random(1)).over, isTrue);
  });

  test('a game survives being saved', () {
    final l = Live(
      called: const [5, 90, 17],
      wins: const {Prize.corners: 'p3'},
      blocked: const {'p1': 6},
    );
    final back = Live.fromMap(l.toMap());
    expect(back.called, l.called);
    expect(back.wins, l.wins);
    expect(back.blocked, l.blocked);
    expect(Live.fromMap(live([]).toMap()).called, isEmpty);
  });

  test('there is a different call for each of the 90 numbers', () {
    expect(calls.length, 90);
    expect({for (final c in calls) c.$1}.length, 90);
    expect({for (final c in calls) c.$2}.length, 90);
  });
}
