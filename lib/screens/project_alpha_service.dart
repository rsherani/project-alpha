import 'alpha_brain_service.dart';
import 'ai_master_service.dart';
import 'world_direction_service.dart';
import 'market_mood_service.dart';
import 'market_cycle_service.dart';
import 'smart_money_service.dart';
import 'portfolio_ai_service.dart';
import 'risk_management_service.dart';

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