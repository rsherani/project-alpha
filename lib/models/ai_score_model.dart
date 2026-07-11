import 'coin_model.dart';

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

class AiDataSourceStatus {
  final String metric;
  final String source;
  final DateTime? lastUpdated;
  final String status;
  final String note;

  const AiDataSourceStatus({
    required this.metric,
    required this.source,
    required this.lastUpdated,
    required this.status,
    required this.note,
  });

  bool get isLive => status == 'Live';

  bool get isEstimated => status == 'Estimated';

  bool get isUnavailable => status == 'Unavailable';
}

class AiDecisionResult {
  final int score;
  final String signal;
  final int confidence;
  final String marketMood;
  final String smartMoneyView;
  final String bitcoinCycleView;
  final String bestOpportunity;
  final String conclusionHi;
  final List<CoinModel> marketCoins;
  final double marketTrendChange24h;
  final int marketTrendScore;
  final int? fearGreed;
  final String? fearGreedClassification;
  final double? btcDominance;
  final double? marketCapChange24h;
  final int bitcoinCycleScore;
  final int smartMoneyScore;
  final bool isCached;
  final DateTime lastUpdated;
  final String statusMessage;
  final List<AiDataSourceStatus> sources;
  final List<String> metricNotes;

  const AiDecisionResult({
    required this.score,
    required this.signal,
    required this.confidence,
    required this.marketMood,
    required this.smartMoneyView,
    required this.bitcoinCycleView,
    required this.bestOpportunity,
    required this.conclusionHi,
    required this.marketCoins,
    required this.marketTrendChange24h,
    required this.marketTrendScore,
    required this.fearGreed,
    required this.fearGreedClassification,
    required this.btcDominance,
    required this.marketCapChange24h,
    required this.bitcoinCycleScore,
    required this.smartMoneyScore,
    required this.isCached,
    required this.lastUpdated,
    required this.statusMessage,
    required this.sources,
    required this.metricNotes,
  });

  AiDecisionResult copyWith({
    int? score,
    String? signal,
    int? confidence,
    String? marketMood,
    String? smartMoneyView,
    String? bitcoinCycleView,
    String? bestOpportunity,
    String? conclusionHi,
    List<CoinModel>? marketCoins,
    double? marketTrendChange24h,
    int? marketTrendScore,
    int? fearGreed,
    String? fearGreedClassification,
    double? btcDominance,
    double? marketCapChange24h,
    int? bitcoinCycleScore,
    int? smartMoneyScore,
    bool? isCached,
    DateTime? lastUpdated,
    String? statusMessage,
    List<AiDataSourceStatus>? sources,
    List<String>? metricNotes,
  }) {
    return AiDecisionResult(
      score: score ?? this.score,
      signal: signal ?? this.signal,
      confidence: confidence ?? this.confidence,
      marketMood: marketMood ?? this.marketMood,
      smartMoneyView: smartMoneyView ?? this.smartMoneyView,
      bitcoinCycleView: bitcoinCycleView ?? this.bitcoinCycleView,
      bestOpportunity: bestOpportunity ?? this.bestOpportunity,
      conclusionHi: conclusionHi ?? this.conclusionHi,
      marketCoins: marketCoins ?? this.marketCoins,
      marketTrendChange24h: marketTrendChange24h ?? this.marketTrendChange24h,
      marketTrendScore: marketTrendScore ?? this.marketTrendScore,
      fearGreed: fearGreed ?? this.fearGreed,
      fearGreedClassification:
          fearGreedClassification ?? this.fearGreedClassification,
      btcDominance: btcDominance ?? this.btcDominance,
      marketCapChange24h: marketCapChange24h ?? this.marketCapChange24h,
      bitcoinCycleScore: bitcoinCycleScore ?? this.bitcoinCycleScore,
      smartMoneyScore: smartMoneyScore ?? this.smartMoneyScore,
      isCached: isCached ?? this.isCached,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      statusMessage: statusMessage ?? this.statusMessage,
      sources: sources ?? this.sources,
      metricNotes: metricNotes ?? this.metricNotes,
    );
  }
}
