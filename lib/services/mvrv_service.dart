class MvrvService {
  static double _value = 1.80;
  static const String dataStatus = "Estimated";
  static const String dataSource = "Project Alpha model";
  static const String note =
      "Estimated model value, not live on-chain MVRV data.";

  static double get value => _value;

  static void update(double newValue) {
    _value = newValue;
  }

  static String get signal {
    if (_value < 1.00) return "STRONG BUY";
    if (_value < 2.40) return "BUY";
    if (_value < 3.20) return "HOLD";
    return "SELL";
  }

  static String get marketPhase {
    if (_value < 1.00) return "Undervalued";
    if (_value < 2.40) return "Accumulation";
    if (_value < 3.20) return "Neutral";
    return "Overvalued";
  }

  static Map<String, dynamic> report() {
    return {
      "value": _value,
      "signal": signal,
      "marketPhase": marketPhase,
      "status": dataStatus,
      "source": dataSource,
      "note": note,
    };
  }
}
