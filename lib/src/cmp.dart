import 'package:lexical_sort/src/iterate.dart';
import 'package:lexical_sort/src/ordering.dart';
import 'package:lexical_sort/src/unicode_alnum.dart';
import 'package:option_result/option_result.dart';

/// Converts an ASCII digit codepoint to its integer value.
int _asciiToInt(int c) {
  return c - 0x30;
}

/// Returns true if [c] is an ASCII digit (0–9).
bool _isAsciiDigit(int c) {
  return c >= 0x30 && c <= 0x39;
}

/// A peekable wrapper around [Iterator<int>] that allows looking ahead
/// one element without consuming it.
class _Peekable {
  _Peekable(this._iterator);

  final Iterator<int> _iterator;
  Option<int> _peeked = const None();
  bool _hasPeeked = false;

  /// Returns the next value without consuming it.
  Option<int> peek() {
    if (!_hasPeeked) {
      _peeked = _iterator.moveNext() ? Some(_iterator.current) : const None();
      _hasPeeked = true;
    }
    return _peeked;
  }

  /// Consumes and returns the next value.
  Option<int> next() {
    if (_hasPeeked) {
      final value = _peeked;
      _hasPeeked = false;
      _peeked = const None();
      return value;
    }
    return _iterator.moveNext() ? Some(_iterator.current) : const None();
  }
}

/// Returns the ordering between [lhs] and [rhs], where alphanumeric
/// characters sort after all other characters.
Ordering _retOrdering(int lhs, int rhs) {
  final isLhsAlnum = isAlphanumeric(lhs);
  final isRhsAlnum = isAlphanumeric(rhs);
  if (isLhsAlnum == isRhsAlnum) {
    return Ordering.fromComparison(lhs.compareTo(rhs));
  } else if (isLhsAlnum) {
    return Ordering.greater;
  } else {
    return Ordering.less;
  }
}

/// Compares [a] and [b] by Unicode scalar value. Used as a deterministic
/// tiebreaker when the primary comparison yields equal.
Ordering _scalarCmp(String a, String b) {
  final ra = a.runes.iterator;
  final rb = b.runes.iterator;
  while (true) {
    final aHas = ra.moveNext();
    final bHas = rb.moveNext();
    if (aHas && bHas) {
      final c = ra.current.compareTo(rb.current);
      if (c != 0) {
        return Ordering.fromComparison(c);
      }
    } else if (aHas) {
      return Ordering.greater;
    } else if (bHas) {
      return Ordering.less;
    } else {
      return Ordering.equal;
    }
  }
}

/// Compares the ASCII digit runs starting at [firstLhs] and [firstRhs],
/// consuming further digits from [it1] and [it2] as needed. Returns
/// `None` if the runs are numerically equal, allowing the caller to
/// continue comparing.
Option<Ordering> _cmpAsciiDigits(
  int firstLhs,
  int firstRhs,
  _Peekable it1,
  _Peekable it2,
) {
  var n1 = _asciiToInt(firstLhs);
  var n2 = _asciiToInt(firstRhs);
  while (true) {
    final d1 = it1.peek().where(_isAsciiDigit);
    final d2 = it2.peek().where(_isAsciiDigit);
    switch ((d1, d2)) {
      case (Some(value: final l), Some(value: final r)):
        n1 = n1 * 10 + _asciiToInt(l);
        n2 = n2 * 10 + _asciiToInt(r);
        it1.next();
        it2.next();
      case (Some(), None()):
        return const Some(Ordering.greater);
      case (None(), Some()):
        return const Some(Ordering.less);
      case (None(), None()):
        if (n1 != n2) {
          return Some(Ordering.fromComparison(n1.compareTo(n2)));
        }
        return const None();
    }
  }
}

/// Compares strings lexicographically.
///
/// For example, `"a" < "ä" < "aa"`.
int lexicalCmp(String s1, String s2) {
  return _lexicalCmp(s1, s2).toComparator();
}

Ordering _lexicalCmp(String s1, String s2) {
  final it1 = _Peekable(iterateLexical(s1).iterator);
  final it2 = _Peekable(iterateLexical(s2).iterator);
  while (true) {
    switch ((it1.next(), it2.next())) {
      case (Some(value: final lhs), Some(value: final rhs)):
        if (lhs != rhs) {
          return _retOrdering(lhs, rhs);
        }
      case (Some(), None()):
        return Ordering.greater;
      case (None(), Some()):
        return Ordering.less;
      case (None(), None()):
        return _scalarCmp(s1, s2);
    }
  }
}

/// Compares strings lexicographically, skipping non-alphanumeric characters.
///
/// For example, `"a" < " ä" < "ä" < "aa"`.
int lexicalOnlyAlnumCmp(String s1, String s2) {
  return _lexicalOnlyAlnumCmp(s1, s2).toComparator();
}

Ordering _lexicalOnlyAlnumCmp(String s1, String s2) {
  final it1 = _Peekable(iterateLexicalOnlyAlnum(s1).iterator);
  final it2 = _Peekable(iterateLexicalOnlyAlnum(s2).iterator);
  while (true) {
    switch ((it1.next(), it2.next())) {
      case (Some(value: final lhs), Some(value: final rhs)):
        if (lhs != rhs) {
          return Ordering.fromComparison(lhs.compareTo(rhs));
        }
      case (Some(), None()):
        return Ordering.greater;
      case (None(), Some()):
        return Ordering.less;
      case (None(), None()):
        return _scalarCmp(s1, s2);
    }
  }
}

/// Compares strings naturally and lexicographically.
///
/// For example, `"a" < "ä" < "aa"`, `"50" < "100"`.
int naturalLexicalCmp(String s1, String s2) {
  return _naturalLexicalCmp(s1, s2).toComparator();
}

Ordering _naturalLexicalCmp(String s1, String s2) {
  final it1 = _Peekable(iterateLexical(s1).iterator);
  final it2 = _Peekable(iterateLexical(s2).iterator);
  while (true) {
    switch ((it1.next(), it2.next())) {
      case (Some(value: final lhs), Some(value: final rhs)):
        if (_isAsciiDigit(lhs) && _isAsciiDigit(rhs)) {
          final result = _cmpAsciiDigits(lhs, rhs, it1, it2);
          if (result case Some(value: final ord)) {
            return ord;
          }
        } else if (lhs != rhs) {
          return _retOrdering(lhs, rhs);
        }
      case (Some(), None()):
        return Ordering.greater;
      case (None(), Some()):
        return Ordering.less;
      case (None(), None()):
        return _scalarCmp(s1, s2);
    }
  }
}

/// Compares strings naturally and lexicographically, skipping non-alphanumeric characters.
///
/// For example, `"a" < " ä" < "ä" < "aa"`, `"50" < "100"`.
int naturalLexicalOnlyAlnumCmp(String s1, String s2) {
  return _naturalLexicalOnlyAlnumCmp(s1, s2).toComparator();
}

Ordering _naturalLexicalOnlyAlnumCmp(String s1, String s2) {
  final it1 = _Peekable(iterateLexicalOnlyAlnum(s1).iterator);
  final it2 = _Peekable(iterateLexicalOnlyAlnum(s2).iterator);
  while (true) {
    switch ((it1.next(), it2.next())) {
      case (Some(value: final lhs), Some(value: final rhs)):
        if (_isAsciiDigit(lhs) && _isAsciiDigit(rhs)) {
          final result = _cmpAsciiDigits(lhs, rhs, it1, it2);
          if (result case Some(value: final ord)) {
            return ord;
          }
        } else if (lhs != rhs) {
          return Ordering.fromComparison(lhs.compareTo(rhs));
        }
      case (Some(), None()):
        return Ordering.greater;
      case (None(), Some()):
        return Ordering.less;
      case (None(), None()):
        return _scalarCmp(s1, s2);
    }
  }
}

/// Compares strings naturally.
///
/// For example, `"50" < "100"`.
int naturalCmp(String s1, String s2) {
  return _naturalCmp(s1, s2).toComparator();
}

Ordering _naturalCmp(String s1, String s2) {
  final it1 = _Peekable(s1.runes.iterator);
  final it2 = _Peekable(s2.runes.iterator);
  while (true) {
    switch ((it1.next(), it2.next())) {
      case (Some(value: final lhs), Some(value: final rhs)):
        if (_isAsciiDigit(lhs) && _isAsciiDigit(rhs)) {
          final result = _cmpAsciiDigits(lhs, rhs, it1, it2);
          if (result case Some(value: final ord)) {
            return ord;
          }
        } else if (lhs != rhs) {
          return Ordering.fromComparison(lhs.compareTo(rhs));
        }
      case (Some(), None()):
        return Ordering.greater;
      case (None(), Some()):
        return Ordering.less;
      case (None(), None()):
        return Ordering.equal;
    }
  }
}

/// Compares strings naturally, skipping non-alphanumeric characters.
///
/// For example, `"a" < " b" < "b"`, `"50" < "100"`.
int naturalOnlyAlnumCmp(String s1, String s2) {
  return _naturalOnlyAlnumCmp(s1, s2).toComparator();
}

Ordering _naturalOnlyAlnumCmp(String s1, String s2) {
  final it1 = _Peekable(s1.runes.where(isAlphanumeric).iterator);
  final it2 = _Peekable(s2.runes.where(isAlphanumeric).iterator);
  while (true) {
    switch ((it1.next(), it2.next())) {
      case (Some(value: final lhs), Some(value: final rhs)):
        if (_isAsciiDigit(lhs) && _isAsciiDigit(rhs)) {
          final result = _cmpAsciiDigits(lhs, rhs, it1, it2);
          if (result case Some(value: final ord)) {
            return ord;
          }
        } else if (lhs != rhs) {
          return Ordering.fromComparison(lhs.compareTo(rhs));
        }
      case (Some(), None()):
        return Ordering.greater;
      case (None(), Some()):
        return Ordering.less;
      case (None(), None()):
        return _scalarCmp(s1, s2);
    }
  }
}

/// Compares strings, skipping non-alphanumeric characters.
///
/// For example, `"a" < " b" < "b"`.
int onlyAlnumCmp(String s1, String s2) {
  return _onlyAlnumCmp(s1, s2).toComparator();
}

Ordering _onlyAlnumCmp(String s1, String s2) {
  final it1 = _Peekable(s1.runes.where(isAlphanumeric).iterator);
  final it2 = _Peekable(s2.runes.where(isAlphanumeric).iterator);
  while (true) {
    switch ((it1.next(), it2.next())) {
      case (Some(value: final lhs), Some(value: final rhs)):
        if (lhs != rhs) {
          return Ordering.fromComparison(lhs.compareTo(rhs));
        }
      case (Some(), None()):
        return Ordering.greater;
      case (None(), Some()):
        return Ordering.less;
      case (None(), None()):
        return _scalarCmp(s1, s2);
    }
  }
}

/// Compares strings, neither lexicographically nor naturally, without skipping characters.
///
/// For example, `"B" < "a" < "b" < "ä"`.
int cmp(String s1, String s2) {
  return _cmp(s1, s2).toComparator();
}

Ordering _cmp(String s1, String s2) {
  final it1 = _Peekable(s1.runes.iterator);
  final it2 = _Peekable(s2.runes.iterator);
  while (true) {
    switch ((it1.next(), it2.next())) {
      case (Some(value: final lhs), Some(value: final rhs)):
        if (lhs != rhs) {
          return Ordering.fromComparison(lhs.compareTo(rhs));
        }
      case (Some(), None()):
        return Ordering.greater;
      case (None(), Some()):
        return Ordering.less;
      case (None(), None()):
        return Ordering.equal;
    }
  }
}
