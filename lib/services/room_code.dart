import 'dart:math';

/// No look-alikes: I, L, O, 0 and 1 are left out.
const codeAlphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
final _code = RegExp('^[$codeAlphabet]{6}\$');

String newCode(Random random) => String.fromCharCodes([
  for (var i = 0; i < 6; i++)
    codeAlphabet.codeUnitAt(random.nextInt(codeAlphabet.length)),
]);

/// Accepts what people type or paste: a code in any case, with spaces, or a
/// whole invite link. Null when there is no valid code in it.
String? normalizeCode(String input) {
  final link = RegExp(r'/r/([A-Za-z0-9]+)').firstMatch(input);
  final code = (link?.group(1) ?? input)
      .replaceAll(RegExp(r'[\s-]'), '')
      .toUpperCase();
  return _code.hasMatch(code) ? code : null;
}

String? codeFromPath(String path) =>
    path.startsWith('/r/') ? normalizeCode(path) : null;
