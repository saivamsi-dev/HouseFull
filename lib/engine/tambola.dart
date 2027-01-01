import 'dart:math';

/// Numbers called before a player who made a wrong claim may claim again.
const bogeyWait = 3;

enum Prize {
  early5('Early Five', 10),
  corners('Four Corners', 10),
  top('Top Line', 15),
  middle('Middle Line', 15),
  bottom('Bottom Line', 15),
  house('House Full', 35);

  const Prize(this.label, this.points);
  final String label;
  final int points;
}

/// Three rows of nine places. 0 is an empty place.
class Ticket {
  const Ticket(this.rows);

  factory Ticket.parse(String text) {
    final all = text.split(',').map(int.parse).toList();
    return Ticket([for (var r = 0; r < 3; r++) all.sublist(r * 9, r * 9 + 9)]);
  }

  factory Ticket.random(Random random) {
    final filled = _layout(random);
    final rows = List.generate(3, (_) => List.filled(9, 0));
    for (var c = 0; c < 9; c++) {
      final low = c == 0 ? 1 : c * 10;
      final high = c == 8 ? 90 : c * 10 + 9;
      final pool = [for (var n = low; n <= high; n++) n]..shuffle(random);
      final places = [
        for (var r = 0; r < 3; r++)
          if (filled[r][c]) r,
      ];
      final chosen = pool.take(places.length).toList()..sort();
      for (var i = 0; i < places.length; i++) {
        rows[places[i]][c] = chosen[i];
      }
    }
    return Ticket(rows);
  }

  /// Which places hold a number: 5 in each row and 1 to 3 in each column.
  static List<List<bool>> _layout(Random random) {
    while (true) {
      final rows = [
        for (var r = 0; r < 3; r++)
          [for (var c = 0; c < 9; c++) c < 5]..shuffle(random),
      ];
      final noEmptyColumn = [for (var c = 0; c < 9; c++) rows.any((r) => r[c])]
          .every((ok) => ok);
      if (noEmptyColumn) return rows;
    }
  }

  final List<List<int>> rows;

  List<int> _row(int r) => [
    for (final n in rows[r])
      if (n != 0) n,
  ];

  List<int> get numbers => [for (var r = 0; r < 3; r++) ..._row(r)];

  bool has(Prize prize, Set<int> marked) => switch (prize) {
    Prize.early5 => numbers.where(marked.contains).length >= 5,
    Prize.corners => [
      _row(0).first,
      _row(0).last,
      _row(2).first,
      _row(2).last,
    ].every(marked.contains),
    Prize.top => _row(0).every(marked.contains),
    Prize.middle => _row(1).every(marked.contains),
    Prize.bottom => _row(2).every(marked.contains),
    Prize.house => numbers.every(marked.contains),
  };

  int leftForHouse(Set<int> marked) =>
      numbers.where((n) => !marked.contains(n)).length;

  @override
  String toString() => rows.expand((r) => r).join(',');
}

enum ClaimResult { won, bogey, taken, blocked, notStamped, over }

/// The part of a game that changes: numbers called and prizes won.
class Live {
  const Live({
    required this.called,
    this.wins = const {},
    this.blocked = const {},
    this.over = false,
  });

  factory Live.fromMap(Map<Object?, Object?> m) => Live(
    called: [
      for (final s in (m['called'] as String).split(','))
        if (s.isNotEmpty) int.parse(s),
    ],
    wins: {
      for (final e in ((m['wins'] as Map?) ?? const {}).entries)
        Prize.values.byName(e.key as String): e.value as String,
    },
    blocked: {
      for (final e in ((m['blocked'] as Map?) ?? const {}).entries)
        e.key as String: (e.value as num).toInt(),
    },
    over: m['over'] == true,
  );

  /// In the order they were called.
  final List<int> called;

  /// The slot of the player who won each prize.
  final Map<Prize, String> wins;

  /// After a bogey: how many numbers must be out before this slot may claim.
  final Map<String, int> blocked;
  final bool over;

  Map<String, Object> toMap() => {
    'n': called.length,
    // Every number is followed by a comma, so the text only ever grows.
    'called': called.map((n) => '$n,').join(),
    if (wins.isNotEmpty)
      'wins': {for (final e in wins.entries) e.key.name: e.value},
    if (blocked.isNotEmpty) 'blocked': blocked,
    'over': over,
  };

  /// Numbers this slot still has to wait for after a bogey.
  int waitFor(String slot) => max(0, (blocked[slot] ?? 0) - called.length);

  int points(String slot) => wins.entries
      .where((e) => e.value == slot)
      .fold(0, (sum, e) => sum + e.key.points);

  /// Calls one more number, or ends the game when all 90 are out.
  Live call(Random random) {
    if (over) return this;
    final left = [
      for (var n = 1; n <= 90; n++)
        if (!called.contains(n)) n,
    ];
    if (left.isEmpty) return _with(over: true);
    return _with(called: [...called, left[random.nextInt(left.length)]]);
  }

  /// [stamped] holds the numbers the player marked on each of their tickets.
  (ClaimResult, Live) claim(
    Prize prize,
    String slot,
    List<Ticket> tickets,
    List<Set<int>> stamped,
  ) {
    if (over) return (ClaimResult.over, this);
    if (wins.containsKey(prize)) return (ClaimResult.taken, this);
    if (waitFor(slot) > 0) return (ClaimResult.blocked, this);
    final out = called.toSet();
    for (var i = 0; i < tickets.length; i++) {
      if (tickets[i].has(prize, stamped[i].intersection(out))) {
        return (
          ClaimResult.won,
          _with(wins: {...wins, prize: slot}, over: prize == Prize.house),
        );
      }
    }
    if (tickets.any((t) => t.has(prize, out))) {
      return (ClaimResult.notStamped, this);
    }
    return (
      ClaimResult.bogey,
      _with(blocked: {...blocked, slot: called.length + bogeyWait}),
    );
  }

  Live _with({
    List<int>? called,
    Map<Prize, String>? wins,
    Map<String, int>? blocked,
    bool? over,
  }) => Live(
    called: called ?? this.called,
    wins: wins ?? this.wins,
    blocked: blocked ?? this.blocked,
    over: over ?? this.over,
  );
}
