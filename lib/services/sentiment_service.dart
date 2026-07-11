class SentimentService {
  static int _score = 65;

  static int get score => _score;

  static void update(int value) {
    _score = value.clamp(0, 100);
  }

  static String get sentiment {
    if (_score >= 80) return "EXTREME BULLISH";
    if (_score >= 60) return "BULLISH";
    if (_score >= 40) return "NEUTRAL";
    if (_score >= 20) return "BEARISH";
    return "EXTREME BEARISH";
  }

  static String get action {
    if (_score >= 80) return "STRONG BUY";
    if (_score >= 60) return "BUY";
    if (_score >= 40) return "HOLD";
    if (_score >= 20) return "SELL";
    return "STRONG SELL";
  }

  static Map<String, dynamic> report() {
    return {
      "score": _score,
      "sentiment": sentiment,
      "action": action,
    };
  }
}