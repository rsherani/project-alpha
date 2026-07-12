import 'market_cycle_service.dart';
import 'smart_money_service.dart';
import 'sentiment_service.dart';

class MarketMoodService {
  static int get score {
    final total =
        MarketCycleService.score +
        SmartMoneyService.score +
        SentimentService.score;

    return (total / 3).round().clamp(0, 100);
  }

  static String get mood {
    if (score >= 80) return "EXTREME BULLISH";
    if (score >= 60) return "BULLISH";
    if (score >= 40) return "NEUTRAL";
    if (score >= 20) return "BEARISH";
    return "EXTREME BEARISH";
  }

  static String get color {
    if (score >= 80) return "GREEN";
    if (score >= 60) return "LIGHT GREEN";
    if (score >= 40) return "ORANGE";
    if (score >= 20) return "RED";
    return "DARK RED";
  }

  static String get recommendation {
    if (score >= 80) return "STRONG BUY";
    if (score >= 60) return "BUY";
    if (score >= 40) return "HOLD";
    return "SELL";
  }

  static Map<String, dynamic> report() {
    return {
      "score": score,
      "mood": mood,
      "color": color,
      "recommendation": recommendation,
    };
  }
}
