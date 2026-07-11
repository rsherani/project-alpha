class BitcoinCycleService {
  static int _score = 70;

  static int get score => _score;

  static void update(int newScore) {
    _score = newScore.clamp(0, 100);
  }

  static String get phase {
    if (_score >= 80) return "Accumulation";
    if (_score >= 60) return "Early Bull Market";
    if (_score >= 40) return "Bull Market";
    if (_score >= 20) return "Distribution";
    return "Bear Market";
  }

  static String get signal {
    if (_score >= 80) return "STRONG BUY";
    if (_score >= 60) return "BUY";
    if (_score >= 40) return "HOLD";
    if (_score >= 20) return "REDUCE RISK";
    return "WAIT";
  }

  static Map<String, dynamic> report() {
    return {
      "score": _score,
      "phase": phase,
      "signal": signal,
    };
  }
}