import '../models/portfolio_model.dart';

class DcaService {
  static const double btcAllocation = 0.50;
  static const double ethAllocation = 0.30;
  static const double bnbAllocation = 0.10;
  static const double cakeAllocation = 0.10;

  static const Map<String, double> fixedAllocations = {
    'BTC': btcAllocation,
    'ETH': ethAllocation,
    'BNB': bnbAllocation,
    'CAKE': cakeAllocation,
  };

  static const Map<String, String> coinIds = {
    'BTC': 'bitcoin',
    'ETH': 'ethereum',
    'BNB': 'binancecoin',
    'CAKE': 'pancakeswap-token',
  };

  static const String priceSourceName = 'CoinGecko Markets';

  static Map<String, double> calculate({
    required double investment,
    required double btcPrice,
    required double ethPrice,
    required double bnbPrice,
    required double cakePrice,
  }) {
    final btcAmount = investment * btcAllocation;
    final ethAmount = investment * ethAllocation;
    final bnbAmount = investment * bnbAllocation;
    final cakeAmount = investment * cakeAllocation;

    return {
      'BTC_USDT': btcAmount,
      'ETH_USDT': ethAmount,
      'BNB_USDT': bnbAmount,
      'CAKE_USDT': cakeAmount,
      'BTC_QTY': btcPrice <= 0 ? 0 : btcAmount / btcPrice,
      'ETH_QTY': ethPrice <= 0 ? 0 : ethAmount / ethPrice,
      'BNB_QTY': bnbPrice <= 0 ? 0 : bnbAmount / bnbPrice,
      'CAKE_QTY': cakePrice <= 0 ? 0 : cakeAmount / cakePrice,
    };
  }

  static double calculateTotalUsdt({
    required double inrDeposit,
    required double usdtBuyPriceInr,
  }) {
    _validatePositive(inrDeposit, 'INR deposit');
    _validatePositive(usdtBuyPriceInr, 'USDT buy price');

    return inrDeposit / usdtBuyPriceInr;
  }

  static Map<String, DcaCoinEntry> calculateCoinAllocations({
    required double totalUsdt,
    required Map<String, double> prices,
  }) {
    _validatePositive(totalUsdt, 'Total USDT');
    _validateRequiredPrices(prices);

    return fixedAllocations.map((symbol, allocation) {
      final allocatedUsdt = totalUsdt * allocation;
      final price = prices[symbol]!;

      return MapEntry(
        symbol,
        DcaCoinEntry(
          coinId: coinIds[symbol] ?? symbol.toLowerCase(),
          symbol: symbol,
          allocationPercent: allocation * 100,
          allocatedUsdt: allocatedUsdt,
          priceSnapshot: price,
          quantity: allocatedUsdt / price,
        ),
      );
    });
  }

  static DcaTransaction buildTransaction({
    String? id,
    DateTime? dateTime,
    required double inrDeposit,
    required double usdtBuyPriceInr,
    required Map<String, double> prices,
  }) {
    final timestamp = dateTime ?? DateTime.now();
    final totalUsdt = calculateTotalUsdt(
      inrDeposit: inrDeposit,
      usdtBuyPriceInr: usdtBuyPriceInr,
    );

    return DcaTransaction(
      id: id ?? 'dca-${timestamp.microsecondsSinceEpoch}',
      dateTime: timestamp,
      inrDeposit: inrDeposit,
      usdtBuyPriceInr: usdtBuyPriceInr,
      totalUsdt: totalUsdt,
      allocations: calculateCoinAllocations(
        totalUsdt: totalUsdt,
        prices: prices,
      ),
    );
  }

  static PortfolioSnapshot buildPortfolioSnapshot({
    required List<DcaTransaction> transactions,
    required Map<String, double> currentPrices,
  }) {
    if (transactions.isEmpty) {
      return PortfolioSnapshot.empty;
    }

    final holdings = <PortfolioHolding>[];

    for (final symbol in fixedAllocations.keys) {
      double totalInvestment = 0;
      double totalQuantity = 0;

      for (final transaction in transactions) {
        final entry = transaction.allocations[symbol];
        if (entry == null) continue;

        totalInvestment += entry.allocatedUsdt;
        totalQuantity += entry.quantity;
      }

      if (totalQuantity == 0 && totalInvestment == 0) {
        continue;
      }

      final currentPrice = currentPrices[symbol] ?? 0;
      final currentValue = totalQuantity * currentPrice;
      final profitLoss = currentValue - totalInvestment;
      final roiPercentage = totalInvestment == 0
          ? 0.0
          : (profitLoss / totalInvestment) * 100;

      holdings.add(
        PortfolioHolding(
          coinId: coinIds[symbol] ?? symbol.toLowerCase(),
          symbol: symbol,
          totalInvestment: totalInvestment,
          totalQuantity: totalQuantity,
          averageBuyPrice: totalQuantity == 0
              ? 0
              : totalInvestment / totalQuantity,
          currentPrice: currentPrice,
          currentPortfolioValue: currentValue,
          profitLoss: profitLoss,
          roiPercentage: roiPercentage,
          currentAllocationPercentage: 0,
        ),
      );
    }

    final currentPortfolioValue = holdings.fold<double>(
      0,
      (sum, holding) => sum + holding.currentPortfolioValue,
    );

    final holdingsWithAllocation = holdings.map((holding) {
      final allocation = currentPortfolioValue == 0
          ? 0.0
          : (holding.currentPortfolioValue / currentPortfolioValue) * 100;

      return PortfolioHolding(
        coinId: holding.coinId,
        symbol: holding.symbol,
        totalInvestment: holding.totalInvestment,
        totalQuantity: holding.totalQuantity,
        averageBuyPrice: holding.averageBuyPrice,
        currentPrice: holding.currentPrice,
        currentPortfolioValue: holding.currentPortfolioValue,
        profitLoss: holding.profitLoss,
        roiPercentage: holding.roiPercentage,
        currentAllocationPercentage: allocation,
      );
    }).toList();

    final totalInrInvestment = transactions.fold<double>(
      0,
      (sum, transaction) => sum + transaction.inrDeposit,
    );
    final totalUsdtPurchased = transactions.fold<double>(
      0,
      (sum, transaction) => sum + transaction.totalUsdt,
    );
    final totalProfitLoss = currentPortfolioValue - totalUsdtPurchased;
    final totalRoiPercentage = totalUsdtPurchased == 0
        ? 0.0
        : (totalProfitLoss / totalUsdtPurchased) * 100;

    return PortfolioSnapshot(
      summary: PortfolioSummary(
        totalInrInvestment: totalInrInvestment,
        totalUsdtPurchased: totalUsdtPurchased,
        currentPortfolioValue: currentPortfolioValue,
        totalProfitLoss: totalProfitLoss,
        totalRoiPercentage: totalRoiPercentage,
        totalDcaEntries: transactions.length,
      ),
      holdings: holdingsWithAllocation,
    );
  }

  static void _validateRequiredPrices(Map<String, double> prices) {
    for (final symbol in fixedAllocations.keys) {
      final price = prices[symbol];
      if (price == null || price <= 0 || price.isNaN || price.isInfinite) {
        throw ArgumentError('Valid live $symbol price is required');
      }
    }
  }

  static void _validatePositive(double value, String label) {
    if (value <= 0 || value.isNaN || value.isInfinite) {
      throw ArgumentError('$label must be greater than zero');
    }
  }
}
