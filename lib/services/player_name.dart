const maxNameLength = 24;

/// The database counts an emoji as two or more, and allows 40 in all.
const _maxStored = 40;

/// Tidies a typed name. Null when nothing usable is left.
String? cleanName(String input) {
  final name = input.replaceAll(RegExp(r'\s+'), ' ').trim();
  var short = '';
  // Counted in whole characters, so an emoji is never cut in half.
  for (final rune in name.runes.take(maxNameLength)) {
    final next = short + String.fromCharCode(rune);
    if (next.length > _maxStored) break;
    short = next;
  }
  short = short.trim();
  return short.isEmpty ? null : short;
}

/// The name on the Google account, ready to keep or change.
String suggestName(String? googleName) => cleanName(googleName ?? '') ?? '';
