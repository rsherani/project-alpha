class AiScoreService {
  // सभी Indicator की Value 0 से 100 के बीच रहेगी।
  static double fearGreedScore = 72;
  static double reserveRiskScore = 78;
  static double mvrvScore = 70;
  static double bitcoinCycleScore = 82;
  static double marketTrendScore = 74;

  // Indicator Weight
  static const double fearGreedWeight = 0.20;
  static const double reserveRiskWeight = 0.25;
  static const double mvrvWeight = 0.20;
  static const double bitcoinCycleWeight = 0.20;
  static const double marketTrendWeight = 0.15;

  static int get totalScore {
    final double calculatedScore =
        (fearGreedScore * fearGreedWeight) +
        (reserveRiskScore * reserveRiskWeight) +
        (mvrvScore * mvrvWeight) +
        (bitcoinCycleScore * bitcoinCycleWeight) +
        (marketTrendScore * marketTrendWeight);

    return calculatedScore.clamp(0, 100).round();
  }

  static String get signal {
    final int score = totalScore;

    if (score >= 80) {
      return '🟢 STRONG BUY';
    }

    if (score >= 65) {
      return '🟢 BUY';
    }

    if (score >= 50) {
      return '🟡 HOLD';
    }

    if (score >= 35) {
      return '🟠 REDUCE RISK';
    }

    return '🔴 SELL / HIGH RISK';
  }

  static String get marketCondition {
    final int score = totalScore;

    if (score >= 80) {
      return 'Strong bullish conditions';
    }

    if (score >= 65) {
      return 'Bullish conditions';
    }

    if (score >= 50) {
      return 'Neutral market conditions';
    }

    if (score >= 35) {
      return 'Weak market conditions';
    }

    return 'High-risk bearish conditions';
  }

  static Map<String, double> get indicatorScores {
    return {
      'Fear & Greed': fearGreedScore,
      'Reserve Risk': reserveRiskScore,
      'MVRV': mvrvScore,
      'Bitcoin Cycle': bitcoinCycleScore,
      'Market Trend': marketTrendScore,
    };
  }
}