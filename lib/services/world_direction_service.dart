import 'market_mood_service.dart';
import 'market_cycle_service.dart';
import 'smart_money_service.dart';
import 'sentiment_service.dart';

class WorldDirectionService {
  static int get score {
    final int total =
        MarketMoodService.score +
        MarketCycleService.score +
        SmartMoneyService.score +
        SentimentService.score;

    return (total / 4).round().clamp(0, 100);
  }

  static String get direction {
    if (score >= 80) return "STRONG POSITIVE";
    if (score >= 60) return "POSITIVE";
    if (score >= 40) return "NEUTRAL";
    if (score >= 20) return "NEGATIVE";
    return "STRONG NEGATIVE";
  }

  static String get action {
    if (score >= 80) return "CONTINUE SIP + STRONG DCA";
    if (score >= 60) return "CONTINUE SIP";
    if (score >= 40) return "HOLD + OBSERVE";
    if (score >= 20) return "REDUCE RISK";
    return "STAY IN USDT";
  }

  static String get confidence {
    if (score >= 75) return "HIGH";
    if (score >= 50) return "MEDIUM";
    return "LOW";
  }

  static Map<String, dynamic> report() {
    return {
      "score": score,
      "direction": direction,
      "action": action,
      "confidence": confidence,
      "marketMood": MarketMoodService.mood,
      "marketCycle": MarketCycleService.phase,
      "smartMoney": SmartMoneyService.trend,
      "sentiment": SentimentService.sentiment,
    };
  }
}