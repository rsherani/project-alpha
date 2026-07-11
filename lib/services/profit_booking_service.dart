import 'portfolio_service.dart';

class ProfitBookingService {
  static String get recommendation {
    final roi = PortfolioService.roi;

    if (roi >= 300) {
      return "Book 50% Profit";
    }

    if (roi >= 200) {
      return "Book 30% Profit";
    }

    if (roi >= 100) {
      return "Book 20% Profit";
    }

    if (roi >= 50) {
      return "Book 10% Profit";
    }

    return "Hold";
  }

  static double get bookingPercentage {
    final roi = PortfolioService.roi;

    if (roi >= 300) return 50;
    if (roi >= 200) return 30;
    if (roi >= 100) return 20;
    if (roi >= 50) return 10;

    return 0;
  }

  static bool get shouldBook =>
      bookingPercentage > 0;

  static Map<String, dynamic> report() {
    return {
      "roi": PortfolioService.roi,
      "recommendation": recommendation,
      "bookingPercentage": bookingPercentage,
      "shouldBook": shouldBook,
    };
  }
}