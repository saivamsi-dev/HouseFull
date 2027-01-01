import 'package:flutter_test/flutter_test.dart';
import 'package:housefull/services/player_name.dart';

void main() {
  test('tidies spaces and refuses empty names', () {
    expect(cleanName('  Sai   Vamsi '), 'Sai Vamsi');
    expect(cleanName('   '), isNull);
    expect(cleanName(''), isNull);
  });

  test('keeps any language and shortens long names', () {
    expect(cleanName('రవి'), 'రవి');
    expect(cleanName('a' * 40), 'a' * maxNameLength);
    expect(cleanName('😎' * 30), '😎' * 20);
  });

  test('suggests the name on the Google account', () {
    expect(suggestName('Sai Ravi Kumar Rao'), 'Sai Ravi Kumar Rao');
    expect(suggestName(null), '');
  });
}
