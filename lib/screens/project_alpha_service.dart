import '../services/alpha_brain_service.dart';
import '../services/ai_master_service.dart';
import '../services/world_direction_service.dart';
import '../services/market_mood_service.dart';
import '../services/market_cycle_service.dart';
import '../services/smart_money_service.dart';
import '../services/portfolio_ai_service.dart';
import '../services/risk_management_service.dart';

class ProjectAlphaService {
  static Map<String, dynamic> dashboard() {
    return {
      "brain": AlphaBrainService.analyze(),
      "master": AiMasterService.dashboard(),
      "world": WorldDirectionService.report(),
      "marketMood": MarketMoodService.report(),
      "marketCycle": MarketCycleService.report(),
      "smartMoney": SmartMoneyService.report(),
      "portfolio": PortfolioAiService.report,
      "risk": RiskManagementService.report(),
    };
  }

  static String get finalSignal =>
      AlphaBrainService.finalSignal;

  static String get summary =>
      AlphaBrainService.summary;

  static int get score =>
      WorldDirectionService.score;

  static bool get isBullish =>
      score >= 60;

  static bool get isBearish =>
      score < 40;
}
