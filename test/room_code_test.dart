import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:housefull/services/room_code.dart';

void main() {
  test('generated codes are valid', () {
    final rng = Random(1);
    for (var i = 0; i < 1000; i++) {
      final code = newCode(rng);
      expect(normalizeCode(code), code);
    }
  });

  test('accepts lowercase, spaces and links', () {
    expect(normalizeCode(' k7m 2qx '), 'K7M2QX');
    expect(normalizeCode('https://x.vercel.app/r/K7M2QX'), 'K7M2QX');
    expect(normalizeCode('Join! https://x.app/r/k7m2qx?a=1'), 'K7M2QX');
  });

  test('rejects anything else', () {
    for (final bad in ['', 'K7M2Q', 'K7M2QXX', 'K7M2Q0', 'K7M2QI', 'a/b.c#d']) {
      expect(normalizeCode(bad), isNull, reason: bad);
    }
  });

  test('reads the code from the page path', () {
    expect(codeFromPath('/r/K7M2QX'), 'K7M2QX');
    expect(codeFromPath('/r/K7M2QX/'), 'K7M2QX');
    expect(codeFromPath('/'), isNull);
    expect(codeFromPath('/r/nope'), isNull);
  });
}
