class Formatter {
  Formatter._();

  static String price(double value) {
    if (value >= 1000) {
      return "\$${value.toStringAsFixed(2)}";
    }

    if (value >= 1) {
      return "\$${value.toStringAsFixed(3)}";
    }

    return "\$${value.toStringAsFixed(6)}";
  }

  static String percent(double value) {
    return "${value >= 0 ? '+' : ''}${value.toStringAsFixed(2)}%";
  }

  static String marketCap(double value) {
    if (value >= 1000000000000) {
      return "\$${(value / 1000000000000).toStringAsFixed(2)}T";
    }

    if (value >= 1000000000) {
      return "\$${(value / 1000000000).toStringAsFixed(2)}B";
    }

    if (value >= 1000000) {
      return "\$${(value / 1000000).toStringAsFixed(2)}M";
    }

    return "\$${value.toStringAsFixed(0)}";
  }

  static String currency(double value) {
    return "₹${value.toStringAsFixed(2)}";
  }

  static String roi(double value) {
    return "${value.toStringAsFixed(2)}%";
  }
}