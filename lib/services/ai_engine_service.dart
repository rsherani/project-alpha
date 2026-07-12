import 'market_analysis_service.dart';
import 'ai_score_service.dart';
import 'market_service.dart';

class AiEngineService {
  static String get aiConclusion {
    if (AiScoreService.score >= 80) {
      return "Strong Buy Opportunity. Continue DCA.";
    }

    if (AiScoreService.score >= 65) {
      return "Bullish Market. Buy on Dips.";
    }

    if (AiScoreService.score >= 50) {
      return "Neutral Market. Hold Existing Positions.";
    }

    return "High Risk. Stay in USDT.";
  }

  static Map<String, dynamic> dashboard() {
    return {
      "score": AiScoreService.score,
      "signal": MarketAnalysisService.overallSignal,
      "marketMood": MarketService.marketMood,
      "bestCoin": MarketAnalysisService.bestCoin,
      "strategy": MarketAnalysisService.strategy,
      "conclusion": aiConclusion,
      "fearGreed": AiScoreService.fearGreed,
      "btcDominance": AiScoreService.btcDominance,
      "altSeason": AiScoreService.altSeason,
    };
  }

  static Future<void> refresh() async {
    await AiScoreService.refresh();
  }
}
