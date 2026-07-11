import 'ai_score_service.dart';
import 'market_service.dart';

class MarketAnalysisService {
  static String get overallSignal {
    final score = AiScoreService.score;

    if (score >= 80) return "🟢 STRONG BUY";
    if (score >= 65) return "🟢 BUY";
    if (score >= 50) return "🟡 HOLD";
    return "🔴 SELL";
  }

  static String get marketMood {
    return MarketService.marketMood;
  }

  static String get bestCoin {
    if (AiScoreService.altSeason >= 70) {
      return "ETH";
    }

    if (AiScoreService.btcDominance >= 55) {
      return "BTC";
    }

    return "BNB";
  }

  static String get strategy {
    if (AiScoreService.score >= 80) {
      return "Aggressive DCA";
    }

    if (AiScoreService.score >= 65) {
      return "Regular SIP";
    }

    if (AiScoreService.score >= 50) {
      return "Hold Position";
    }

    return "Stay in USDT";
  }

  static bool get isBullish =>
      AiScoreService.score >= 65;

  static bool get isBearish =>
      AiScoreService.score < 50;
}