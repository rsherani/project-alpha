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

  static String inr(double value) {
    return "₹${_withCommas(value, fractionDigits: 2)}";
  }

  static String usdt(double value) {
    return "${_withCommas(value, fractionDigits: 2)} USDT";
  }

  static String usdtPrice(double value) {
    if (value >= 1000) {
      return "\$${_withCommas(value, fractionDigits: 2)}";
    }

    if (value >= 1) {
      return "\$${value.toStringAsFixed(4)}";
    }

    return "\$${value.toStringAsFixed(8)}";
  }

  static String cryptoQuantity(double value) {
    if (value >= 1) {
      return value.toStringAsFixed(6);
    }

    return value.toStringAsFixed(8);
  }

  static String signedUsdt(double value) {
    final sign = value >= 0 ? '+' : '-';
    return "$sign${usdt(value.abs())}";
  }

  static String roi(double value) {
    return "${value.toStringAsFixed(2)}%";
  }

  static String signedPercent(double value) {
    return "${value >= 0 ? '+' : ''}${value.toStringAsFixed(2)}%";
  }

  static String dateTime(DateTime value) {
    final local = value.toLocal();
    final year = local.year.toString().padLeft(4, '0');
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return "$day/$month/$year $hour:$minute";
  }

  static String _withCommas(double value, {required int fractionDigits}) {
    final fixed = value.toStringAsFixed(fractionDigits);
    final parts = fixed.split('.');
    final whole = parts.first;
    final buffer = StringBuffer();

    for (var index = 0; index < whole.length; index++) {
      final positionFromEnd = whole.length - index;
      buffer.write(whole[index]);

      if (positionFromEnd > 1 && positionFromEnd % 3 == 1) {
        buffer.write(',');
      }
    }

    return parts.length == 1 ? buffer.toString() : "$buffer.${parts.last}";
  }
}
