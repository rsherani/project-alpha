class BitcoinCycleService {
  static int _score = 70;
  static String dataStatus = "Estimated";
  static String dataSource = "Project Alpha model";
  static DateTime? lastUpdated;

  static int get score => _score;

  static void update(
    int newScore, {
    String? status,
    String? source,
    DateTime? updatedAt,
  }) {
    _score = newScore.clamp(0, 100);
    if (status != null) dataStatus = status;
    if (source != null) dataSource = source;
    if (updatedAt != null) lastUpdated = updatedAt;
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
      "status": dataStatus,
      "source": dataSource,
      "lastUpdated": lastUpdated,
    };
  }
}
