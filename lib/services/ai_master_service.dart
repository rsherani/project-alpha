import 'world_direction_service.dart';
import 'market_mood_service.dart';
import 'market_cycle_service.dart';
import 'smart_money_service.dart';
import 'decision_engine_service.dart';
import 'portfolio_ai_service.dart';
import 'risk_management_service.dart';
import 'profit_booking_service.dart';

class AiMasterService {
  static Map<String, dynamic> dashboard() {
    return {
      "worldDirection": WorldDirectionService.report(),
      "marketMood": MarketMoodService.report(),
      "marketCycle": MarketCycleService.report(),
      "smartMoney": SmartMoneyService.report(),
      "decision": DecisionEngineService.report,
      "portfolio": PortfolioAiService.report,
      "risk": RiskManagementService.report(),
      "profitBooking": ProfitBookingService.report(),
    };
  }

  static String get finalDecision {
    final score = WorldDirectionService.score;

    if (score >= 80) {
      return "🟢 STRONG BUY";
    }

    if (score >= 60) {
      return "🟢 BUY";
    }

    if (score >= 40) {
      return "🟡 HOLD";
    }

    return "🔴 SELL";
  }

  static String get finalMessage {
    final score = WorldDirectionService.score;

    if (score >= 80) {
      return "Continue SIP + Aggressive DCA";
    }

    if (score >= 60) {
      return "Continue Monthly SIP";
    }

    if (score >= 40) {
      return "Hold & Wait";
    }

    return "Stay in USDT";
  }
}