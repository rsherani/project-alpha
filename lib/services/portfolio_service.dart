import '../models/portfolio_model.dart';

class PortfolioService {
  static final List<PortfolioModel> _portfolio = [];

  static List<PortfolioModel> get portfolio => _portfolio;

  static void addCoin(PortfolioModel coin) {
    _portfolio.add(coin);
  }

  static void updateCoin(int index, PortfolioModel coin) {
    if (index >= 0 && index < _portfolio.length) {
      _portfolio[index] = coin;
    }
  }

  static void removeCoin(int index) {
    if (index >= 0 && index < _portfolio.length) {
      _portfolio.removeAt(index);
    }
  }

  static double get totalInvestment {
    return _portfolio.fold(
      0,
      (sum, coin) => sum + coin.totalInvestment,
    );
  }

  static double get currentValue {
    return _portfolio.fold(
      0,
      (sum, coin) => sum + coin.currentValue,
    );
  }

  static double get profitLoss {
    return currentValue - totalInvestment;
  }

  static double get roi {
    if (totalInvestment == 0) return 0;

    return (profitLoss / totalInvestment) * 100;
  }

  static void clear() {
    _portfolio.clear();
  }
}