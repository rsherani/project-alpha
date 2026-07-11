class ReserveRiskService {
  static double _value = 0.45;

  static double get value => _value;

  static void update(double newValue) {
    _value = newValue;
  }

  static String get signal {
    if (_value < 0.20) return "STRONG BUY";
    if (_value < 0.40) return "BUY";
    if (_value < 0.60) return "HOLD";
    return "SELL";
  }

  static String get marketPhase {
    if (_value < 0.20) return "Deep Value";
    if (_value < 0.40) return "Accumulation";
    if (_value < 0.60) return "Neutral";
    return "Overheated";
  }

  static Map<String, dynamic> report() {
    return {
      "value": _value,
      "signal": signal,
      "marketPhase": marketPhase,
    };
  }
}