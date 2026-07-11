import 'ai_master_service.dart';
import 'world_direction_service.dart';
import 'market_mood_service.dart';
import 'market_cycle_service.dart';
import 'smart_money_service.dart';

class AlphaBrainService {
  static Map<String, dynamic> analyze() {
    return {
      "decision": AiMasterService.finalDecision,
      "message": AiMasterService.finalMessage,
      "worldDirection": WorldDirectionService.direction,
      "marketMood": MarketMoodService.mood,
      "marketCycle": MarketCycleService.phase,
      "smartMoney": SmartMoneyService.trend,
      "score": WorldDirectionService.score,
    };
  }

  static String get finalSignal {
    return AiMasterService.finalDecision;
  }

  static String get summary {
    return "${WorldDirectionService.direction} | "
        "${MarketMoodService.mood} | "
        "${MarketCycleService.phase}";
  }

  static bool get isBuy =>
      finalSignal.contains("BUY");

  static bool get isSell =>
      finalSignal.contains("SELL");

  static bool get isHold =>
      finalSignal.contains("HOLD");
}