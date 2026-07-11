import 'bitcoin_cycle_service.dart';
import 'mvrv_service.dart';
import 'reserve_risk_service.dart';
import 'sentiment_service.dart';

class MarketCycleService {
  static int get score {
    int total = 0;

    total += BitcoinCycleService.score;

    total += ((4 - MvrvService.value).clamp(0, 4) * 25).round();

    total += ((1 - ReserveRiskService.value).clamp(0, 1) * 100).round();

    total += SentimentService.score;

    return (total / 4).round().clamp(0, 100);
  }

  static String get phase {
    if (score >= 80) return "ACCUMULATION";
    if (score >= 60) return "EARLY BULL";
    if (score >= 40) return "BULL";
    if (score >= 20) return "DISTRIBUTION";
    return "BEAR";
  }

  static String get signal {
    if (score >= 80) return "STRONG BUY";
    if (score >= 60) return "BUY";
    if (score >= 40) return "HOLD";
    return "SELL";
  }

  static Map<String, dynamic> report() {
    return {
      "score": score,
      "phase": phase,
      "signal": signal,
    };
  }
}