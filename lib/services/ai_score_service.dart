import 'altseason_service.dart';
import 'btc_dominance_service.dart';
import 'fear_greed_service.dart';
import '../models/ai_score_model.dart';
import 'market_service.dart';

class AiScoreService {
  // सभी Indicator की Value 0 से 100 के बीच रहेगी।
  static double fearGreedScore = 72;
  static double reserveRiskScore = 78;
  static double mvrvScore = 70;
  static double bitcoinCycleScore = 82;
  static double marketTrendScore = 74;
  static double btcDominanceValue = 55;
  static int altSeasonScore = 45;
  static AiDecisionResult? latestResult;

  static String dataStatus = "Model defaults";
  static String dataSource = "Project Alpha model";
  static DateTime? lastUpdated;

  static String fearGreedStatus = "Model default";
  static String fearGreedSource = "Project Alpha model";
  static DateTime? fearGreedLastUpdated;

  static String btcDominanceStatus = "Model default";
  static String btcDominanceSource = "Project Alpha model";
  static DateTime? btcDominanceLastUpdated;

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

  static int get score => totalScore;

  static int get fearGreed => fearGreedScore.round();

  static double get btcDominance => btcDominanceValue;

  static int get altSeason => altSeasonScore;

  static void updateIndicators({
    double? fearGreed,
    double? reserveRisk,
    double? mvrv,
    double? bitcoinCycle,
    double? marketTrend,
    double? btcDominance,
    int? altSeason,
    String? status,
    String? source,
    DateTime? updatedAt,
    String? fearGreedStatusText,
    String? fearGreedSourceText,
    DateTime? fearGreedUpdatedAt,
    String? btcDominanceStatusText,
    String? btcDominanceSourceText,
    DateTime? btcDominanceUpdatedAt,
  }) {
    if (fearGreed != null) {
      fearGreedScore = fearGreed.clamp(0, 100).toDouble();
    }

    if (reserveRisk != null) {
      reserveRiskScore = reserveRisk.clamp(0, 100).toDouble();
    }

    if (mvrv != null) {
      mvrvScore = mvrv.clamp(0, 100).toDouble();
    }

    if (bitcoinCycle != null) {
      bitcoinCycleScore = bitcoinCycle.clamp(0, 100).toDouble();
    }

    if (marketTrend != null) {
      marketTrendScore = marketTrend.clamp(0, 100).toDouble();
    }

    if (btcDominance != null) {
      btcDominanceValue = btcDominance.clamp(0, 100).toDouble();
    }

    if (altSeason != null) {
      altSeasonScore = altSeason.clamp(0, 100);
    }

    MarketService.updateIndicators(
      fear: fearGreedScore,
      dominance: btcDominanceValue,
      alt: altSeasonScore.toDouble(),
    );

    if (status != null) dataStatus = status;
    if (source != null) dataSource = source;
    if (updatedAt != null) lastUpdated = updatedAt;
    if (fearGreedStatusText != null) {
      fearGreedStatus = fearGreedStatusText;
    }
    if (fearGreedSourceText != null) {
      fearGreedSource = fearGreedSourceText;
    }
    if (fearGreedUpdatedAt != null) {
      fearGreedLastUpdated = fearGreedUpdatedAt;
    }
    if (btcDominanceStatusText != null) {
      btcDominanceStatus = btcDominanceStatusText;
    }
    if (btcDominanceSourceText != null) {
      btcDominanceSource = btcDominanceSourceText;
    }
    if (btcDominanceUpdatedAt != null) {
      btcDominanceLastUpdated = btcDominanceUpdatedAt;
    }
  }

  static void applyDecision(AiDecisionResult result) {
    latestResult = result;

    updateIndicators(
      fearGreed: (result.fearGreed ?? 50).toDouble(),
      bitcoinCycle: result.bitcoinCycleScore.toDouble(),
      marketTrend: result.marketTrendScore.toDouble(),
      btcDominance: result.btcDominance,
      altSeason: result.btcDominance == null
          ? null
          : AltSeasonService.calculate(result.btcDominance!),
      status: result.isCached ? "Cached" : "Live",
      source: result.sources
          .where((source) => source.isLive)
          .map((source) => source.source)
          .toSet()
          .join(", "),
      updatedAt: result.lastUpdated,
      fearGreedStatusText: result.fearGreed == null
          ? "Unavailable"
          : result.isCached
          ? "Cached"
          : "Live",
      fearGreedSourceText: "Alternative.me",
      fearGreedUpdatedAt: _sourceUpdatedAt(result, "Fear & Greed Index"),
      btcDominanceStatusText: result.btcDominance == null
          ? "Unavailable"
          : result.isCached
          ? "Cached"
          : "Live",
      btcDominanceSourceText: "CoinGecko Global",
      btcDominanceUpdatedAt: _sourceUpdatedAt(result, "Bitcoin Dominance"),
    );
  }

  static DateTime? _sourceUpdatedAt(AiDecisionResult result, String metric) {
    for (final source in result.sources) {
      if (source.metric == metric) {
        return source.lastUpdated;
      }
    }

    return null;
  }

  static Future<void> refresh() async {
    final int fearGreedIndex = await FearGreedService.getFearGreedIndex();
    final double dominance = await BtcDominanceService.getDominance();

    updateIndicators(
      fearGreed: fearGreedIndex.toDouble(),
      btcDominance: dominance,
      altSeason: AltSeasonService.calculate(dominance),
    );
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
