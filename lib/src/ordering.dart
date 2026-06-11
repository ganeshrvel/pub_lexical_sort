/// Represents the result of a comparison: less than, equal to, or greater than.
enum Ordering {
  less,
  equal,
  greater;

  /// Creates an [Ordering] from the result of [Comparable.compareTo].
  factory Ordering.fromComparison(int value) {
    if (value < 0) {
      return Ordering.less;
    }
    if (value > 0) {
      return Ordering.greater;
    }
    return Ordering.equal;
  }

  /// Returns -1, 0, or 1 for use with [Comparator] functions.
  int toComparator() {
    switch (this) {
      case Ordering.less:
        return -1;
      case Ordering.equal:
        return 0;
      case Ordering.greater:
        return 1;
    }
  }

  /// Returns [other] if this is [equal], otherwise returns this.
  Ordering then(Ordering other) {
    if (this == Ordering.equal) {
      return other;
    }
    return this;
  }

  /// Returns the result of [f] if this is [equal], otherwise returns this.
  Ordering thenWith(Ordering Function() f) {
    if (this == Ordering.equal) {
      return f();
    }
    return this;
  }
}
