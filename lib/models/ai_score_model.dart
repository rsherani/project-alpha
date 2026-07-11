class AiScoreModel {
  final int score;
  final String signal;
  final String marketCondition;

  final int fearGreed;
  final double btcDominance;
  final int altSeason;
  final int reserveRisk;
  final int mvrv;
  final int bitcoinCycle;

  const AiScoreModel({
    required this.score,
    required this.signal,
    required this.marketCondition,
    required this.fearGreed,
    required this.btcDominance,
    required this.altSeason,
    required this.reserveRisk,
    required this.mvrv,
    required this.bitcoinCycle,
  });

  factory AiScoreModel.fromJson(Map<String, dynamic> json) {
    return AiScoreModel(
      score: json['score'] ?? 0,
      signal: json['signal'] ?? '',
      marketCondition: json['marketCondition'] ?? '',
      fearGreed: json['fearGreed'] ?? 0,
      btcDominance: (json['btcDominance'] ?? 0).toDouble(),
      altSeason: json['altSeason'] ?? 0,
      reserveRisk: json['reserveRisk'] ?? 0,
      mvrv: json['mvrv'] ?? 0,
      bitcoinCycle: json['bitcoinCycle'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'score': score,
      'signal': signal,
      'marketCondition': marketCondition,
      'fearGreed': fearGreed,
      'btcDominance': btcDominance,
      'altSeason': altSeason,
      'reserveRisk': reserveRisk,
      'mvrv': mvrv,
      'bitcoinCycle': bitcoinCycle,
    };
  }

  AiScoreModel copyWith({
    int? score,
    String? signal,
    String? marketCondition,
    int? fearGreed,
    double? btcDominance,
    int? altSeason,
    int? reserveRisk,
    int? mvrv,
    int? bitcoinCycle,
  }) {
    return AiScoreModel(
      score: score ?? this.score,
      signal: signal ?? this.signal,
      marketCondition: marketCondition ?? this.marketCondition,
      fearGreed: fearGreed ?? this.fearGreed,
      btcDominance: btcDominance ?? this.btcDominance,
      altSeason: altSeason ?? this.altSeason,
      reserveRisk: reserveRisk ?? this.reserveRisk,
      mvrv: mvrv ?? this.mvrv,
      bitcoinCycle: bitcoinCycle ?? this.bitcoinCycle,
    );
  }
}