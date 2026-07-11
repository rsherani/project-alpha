import 'whale_tracker_service.dart';
import 'reserve_risk_service.dart';
import 'mvrv_service.dart';

class SmartMoneyService {
  static int get score {
    int score = 0;

    if (WhaleTrackerService.whaleScore >= 60) {
      score += 40;
    }

    if (ReserveRiskService.value < 0.40) {
      score += 30;
    }

    if (MvrvService.value < 2.40) {
      score += 30;
    }

    return score.clamp(0, 100);
  }

  static String get signal {
    if (score >= 80) return "STRONG BUY";
    if (score >= 60) return "BUY";
    if (score >= 40) return "HOLD";
    return "SELL";
  }

  static String get trend {
    if (score >= 80) return "Whales Accumulating";
    if (score >= 60) return "Smart Money Buying";
    if (score >= 40) return "Neutral";
    return "Distribution";
  }

  static Map<String, dynamic> report() {
    return {
      "score": score,
      "signal": signal,
      "trend": trend,
    };
  }
}