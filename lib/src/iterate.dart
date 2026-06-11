import 'package:any_ascii/any_ascii.dart';
import 'package:lexical_sort/src/unicode_alnum.dart';

/// Returns true if [c] is a 7-bit ASCII codepoint.
bool _isAscii(int c) {
  return c <= 0x7F;
}

/// Returns true if [c] is an ASCII alphanumeric codepoint (0–9, A–Z, a–z).
bool _isAsciiAlphanumeric(int c) {
  return (c >= 0x30 && c <= 0x39) ||
      (c >= 0x41 && c <= 0x5A) ||
      (c >= 0x61 && c <= 0x7A);
}

/// Converts an ASCII uppercase letter to lowercase. All other codepoints
/// are returned unchanged.
int _toAsciiLowercase(int c) {
  if (c >= 0x41 && c <= 0x5A) {
    return c + 0x20;
  }
  return c;
}

/// Returns true if [c] is a combining diacritical mark (U+0300–U+036F).
bool _combiningDiacritical(int c) {
  return c >= 0x300 && c <= 0x36F;
}

/// Returns an iterable over one codepoint, converted to lowercase and
/// transliterated to ASCII if alphanumeric. Non-alphanumeric non-ASCII
/// characters are yielded as-is, except combining diacritical marks which
/// are dropped.
Iterable<int> iterateLexicalChar(int c) sync* {
  if (_isAscii(c)) {
    yield _toAsciiLowercase(c);
  } else if (isAlphanumeric(c)) {
    final s = anyAsciiChar(String.fromCharCode(c));
    if (s.isEmpty) {
      yield c;
    } else {
      for (final unit in s.codeUnits) {
        yield _toAsciiLowercase(unit);
      }
    }
  } else if (_combiningDiacritical(c)) {
    return;
  } else {
    yield c;
  }
}

/// Returns an iterable over one codepoint, converted to lowercase and
/// transliterated to ASCII if alphanumeric. Non-alphanumeric characters
/// are dropped entirely.
Iterable<int> iterateLexicalCharOnlyAlnum(int c) sync* {
  if (_isAscii(c)) {
    if (_isAsciiAlphanumeric(c)) {
      yield _toAsciiLowercase(c);
    }
    return;
  }
  if (isAlphanumeric(c)) {
    final s = anyAsciiChar(String.fromCharCode(c));
    if (s.isEmpty) {
      yield c;
    } else {
      for (final unit in s.codeUnits) {
        yield _toAsciiLowercase(unit);
      }
    }
  }
}

/// Returns an iterable over the codepoints of [s], converted to lowercase
/// and transliterated to ASCII where alphanumeric.
Iterable<int> iterateLexical(String s) {
  return s.runes.expand(iterateLexicalChar);
}

/// Returns an iterable over the alphanumeric codepoints of [s], converted
/// to lowercase and transliterated to ASCII. Non-alphanumeric characters
/// are skipped.
Iterable<int> iterateLexicalOnlyAlnum(String s) {
  return s.runes.expand(iterateLexicalCharOnlyAlnum);
}
