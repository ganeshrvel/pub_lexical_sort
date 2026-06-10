enum Ordering {
  less,
  equal,
  greater;

  factory Ordering.fromComparison(int value) {
    if (value < 0) {
      return Ordering.less;
    }
    if (value > 0) {
      return Ordering.greater;
    }
    return Ordering.equal;
  }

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
}
