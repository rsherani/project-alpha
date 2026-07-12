class WhaleTrackerService {
  static double _whaleScore = 65;

  static double get whaleScore => _whaleScore;

  static void update(double score) {
    _whaleScore = score.clamp(0, 100);
  }

  static String get signal {
    if (_whaleScore >= 80) return "STRONG ACCUMULATION";
    if (_whaleScore >= 60) return "ACCUMULATION";
    if (_whaleScore >= 40) return "NEUTRAL";
    if (_whaleScore >= 20) return "DISTRIBUTION";
    return "STRONG DISTRIBUTION";
  }

  static bool get isBuying => _whaleScore >= 60;

  static bool get isSelling => _whaleScore < 40;

  static Map<String, dynamic> report() {
    return {
      "score": _whaleScore,
      "signal": signal,
      "buying": isBuying,
      "selling": isSelling,
    };
  }
}
