import 'decision_engine_service.dart';
import 'portfolio_service.dart';

class PortfolioAiService {
  static String get recommendation {
    final roi = PortfolioService.roi;
    final score = DecisionEngineService.score;

    if (score >= 80 && roi < 20) {
      return "Continue SIP";
    }

    if (score >= 65 && roi >= 20) {
      return "Hold Position";
    }

    if (score >= 50) {
      return "Wait & Watch";
    }

    return "Move Gradually To USDT";
  }

  static String get profitBooking {
    final roi = PortfolioService.roi;

    if (roi >= 200) return "Book 40% Profit";
    if (roi >= 100) return "Book 25% Profit";
    if (roi >= 50) return "Book 10% Profit";

    return "No Profit Booking";
  }

  static Map<String, dynamic> get report {
    return {
      "investment": PortfolioService.totalInvestment,
      "currentValue": PortfolioService.currentValue,
      "profitLoss": PortfolioService.profitLoss,
      "roi": PortfolioService.roi,
      "recommendation": recommendation,
      "profitBooking": profitBooking,
    };
  }
}
