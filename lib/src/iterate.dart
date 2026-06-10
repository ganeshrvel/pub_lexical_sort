import 'package:any_ascii/any_ascii.dart';
import 'package:lexical_sort/src/unicode_alnum.dart';

bool _isAscii(int c) {
  return c <= 0x7F;
}

bool _isAsciiAlphanumeric(int c) {
  return (c >= 0x30 && c <= 0x39) ||
      (c >= 0x41 && c <= 0x5A) ||
      (c >= 0x61 && c <= 0x7A);
}

int _toAsciiLowercase(int c) {
  if (c >= 0x41 && c <= 0x5A) {
    return c + 0x20;
  }
  return c;
}

bool _combiningDiacritical(int c) {
  return c >= 0x300 && c <= 0x36F;
}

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

Iterable<int> iterateLexical(String s) {
  return s.runes.expand(iterateLexicalChar);
}

Iterable<int> iterateLexicalOnlyAlnum(String s) {
  return s.runes.expand(iterateLexicalCharOnlyAlnum);
}
