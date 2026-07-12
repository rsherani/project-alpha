import 'package:flutter_test/flutter_test.dart';
import 'package:project_alpha/models/portfolio_model.dart';
import 'package:project_alpha/services/analytics_service.dart';
import 'package:project_alpha/services/dca_service.dart';
import 'package:project_alpha/services/portfolio_service.dart';
import 'package:project_alpha/services/profit_booking_service.dart';
import 'package:project_alpha/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.initialize();
    await StorageService.clear();
    await PortfolioService.loadDcaTransactions();
    await ProfitBookingService.loadProfitBookingTransactions();
  });

  test('aggregates total INR investment and USDT purchased', () {
    final snapshot = _snapshot();

    expect(snapshot.executiveSummary.totalInrInvested, 30000);
    expect(snapshot.executiveSummary.totalUsdtPurchased, 300);
  });

  test('calculates current remaining portfolio value', () {
    final snapshot = _snapshot();

    expect(snapshot.executiveSummary.currentPortfolioValue, closeTo(780, 0.001));
  });

  test('aggregates realized profit from profit-booking transactions', () {
    final snapshot = _snapshot();

    expect(snapshot.executiveSummary.realizedProfit, 50);
  });

  test('calculates unrealized profit on remaining holdings', () {
    final snapshot = _snapshot();

    expect(snapshot.executiveSummary.unrealizedProfit, closeTo(510, 0.001));
  });

  test('calculates total combined profit', () {
    final snapshot = _snapshot();

    expect(snapshot.executiveSummary.totalCombinedProfit, closeTo(560, 0.001));
  });

  test('calculates portfolio ROI from combined profit', () {
    final snapshot = _snapshot();

    expect(snapshot.executiveSummary.portfolioRoi, closeTo(186.666, 0.001));
  });

  test('groups DCA performance by month', () {
    final snapshot = _snapshot();

    expect(snapshot.monthlyPerformance.length, 2);
    expect(snapshot.monthlyPerformance.first.monthKey, '2026-02');
    expect(snapshot.monthlyPerformance.first.inrInvested, 20000);
    expect(snapshot.monthlyPerformance.first.quantities['CAKE'], 20);
  });

  test('calculates coin-wise performance', () {
    final snapshot = _snapshot();
    final btc = _coin(snapshot, 'BTC');

    expect(btc.totalInvested, 150);
    expect(btc.totalQuantity, closeTo(0.005, 0.0000001));
    expect(btc.remainingQuantity, closeTo(0.004, 0.0000001));
    expect(btc.averageBuyPrice, closeTo(30000, 0.001));
    expect(btc.roi, closeTo(220, 0.001));
  });

  test('calculates current allocation percentage', () {
    final snapshot = _snapshot();
    final btc = _coin(snapshot, 'BTC');

    expect(btc.currentAllocation, closeTo(51.282, 0.001));
  });

  test('calculates target allocation difference', () {
    final snapshot = _snapshot();
    final cake = _coin(snapshot, 'CAKE');

    expect(cake.targetAllocation, 10);
    expect(cake.allocationDifference, closeTo(2.820, 0.001));
    expect(cake.allocationStatus, 'Overweight');
  });

  test('calculates best and worst coin performance', () {
    final snapshot = _snapshot();

    expect(snapshot.bestWorstAnalytics.bestPerformingCoin?.symbol, 'BTC');
    expect(snapshot.bestWorstAnalytics.worstPerformingCoin?.symbol, 'BNB');
    expect(snapshot.bestWorstAnalytics.highestRoiCoin?.symbol, 'CAKE');
  });

  test('filters DCA and sell transactions by date range', () {
    final snapshot = _snapshot(
      filter: ReportsDateFilter.custom(
        startDate: DateTime.utc(2026, 2),
        endDate: DateTime.utc(2026, 3),
      ),
    );

    expect(snapshot.executiveSummary.totalDcaEntries, 1);
    expect(snapshot.executiveSummary.totalSellEntries, 1);
    expect(snapshot.executiveSummary.totalUsdtPurchased, 200);
  });

  test('calculates average deposit', () {
    final snapshot = _snapshot();

    expect(snapshot.dcaHistoryAnalytics.averageInrDeposit, 15000);
  });

  test('calculates average DCA interval', () {
    final snapshot = _snapshot();

    expect(snapshot.dcaHistoryAnalytics.averageDaysBetweenEntries, 31);
  });

  test('builds profit-booking analytics', () {
    final snapshot = _snapshot();
    final analytics = snapshot.profitBookingAnalytics;

    expect(analytics.totalSoldValue, 80);
    expect(analytics.totalRealizedProfit, 50);
    expect(analytics.averageSellPriceByCoin['BTC'], 80000);
    expect(analytics.sellTransactions, 1);
    expect(analytics.bestTransaction?.id, 'sell-1');
  });

  test('handles an empty portfolio', () {
    final snapshot = _snapshot(dcaTransactions: const [], profitBookings: const []);

    expect(snapshot.executiveSummary.totalDcaEntries, 0);
    expect(snapshot.executiveSummary.currentPortfolioValue, 0);
    expect(snapshot.monthlyPerformance, isEmpty);
    expect(snapshot.coinPerformance.every((coin) => coin.totalInvested == 0), isTrue);
  });

  test('does not present fake current values when prices are missing', () {
    final snapshot = _snapshot(currentPrices: const {}, priceStatus: 'Unavailable');

    expect(snapshot.hasCurrentPrices, isFalse);
    expect(snapshot.executiveSummary.currentPortfolioValue, isNull);
    expect(_coin(snapshot, 'BTC').currentValue, isNull);
  });

  test('loads JSON-compatible stored DCA and sell data', () async {
    await StorageService.save(
      PortfolioService.dcaStorageKey,
      _dcaTransactions().map((transaction) => transaction.toJson()).toList(),
    );
    await StorageService.save(
      ProfitBookingService.profitBookingStorageKey,
      [_profitBooking().toJson()],
    );

    final snapshot = await AnalyticsService.loadStoredSnapshot(
      filter: const ReportsDateFilter.allTime(),
      currentPrices: _currentPrices,
      priceStatus: 'Live',
      priceSource: 'Test',
    );

    expect(snapshot.executiveSummary.totalDcaEntries, 2);
    expect(snapshot.executiveSummary.totalSellEntries, 1);
    expect(snapshot.executiveSummary.totalCombinedProfit, closeTo(560, 0.001));
  });

  test('uses no fake-data fallback for missing current prices', () {
    final snapshot = _snapshot(currentPrices: const {}, priceStatus: 'Unavailable');

    expect(snapshot.growthPoints.any((point) => point.status == 'Live'), isFalse);
    expect(snapshot.growthPoints.any((point) => point.status == 'Cached'), isFalse);
    expect(
      snapshot.aiRiskSummary.inputs
          .firstWhere((input) => input.label == 'Portfolio Prices')
          .status,
      'Unavailable',
    );
  });

  test('does not perform automatic trading actions', () async {
    final snapshot = _snapshot();
    final storedBookings = await ProfitBookingService.loadProfitBookingTransactions();

    expect(snapshot.containsAutomaticTradingAction, isFalse);
    expect(snapshot.profitBookingAnalytics.containsAutomaticTradingAction, isFalse);
    expect(storedBookings, isEmpty);
  });

  test('keeps export summary planned without fake export action', () {
    final snapshot = _snapshot();

    expect(snapshot.exportSummary.rows.first, contains('planned'));
    expect(snapshot.exportSummary.rows.first, contains('not implemented'));
  });
}

ReportsAnalyticsSnapshot _snapshot({
  List<DcaTransaction>? dcaTransactions,
  List<ProfitBookingTransaction>? profitBookings,
  Map<String, double> currentPrices = _currentPrices,
  String priceStatus = 'Live',
  ReportsDateFilter filter = const ReportsDateFilter.allTime(),
}) {
  return AnalyticsService.buildReportsSnapshot(
    dcaTransactions: dcaTransactions ?? _dcaTransactions(),
    profitBookings: profitBookings ?? [_profitBooking()],
    settings: const ProfitBookingSettings.defaults(),
    filter: filter,
    currentPrices: currentPrices,
    priceStatus: priceStatus,
    priceSource: 'Test prices',
    now: DateTime.utc(2026, 3, 1),
  );
}

List<DcaTransaction> _dcaTransactions() {
  return [
    _dca(
      id: 'dca-1',
      dateTime: DateTime.utc(2026, 1, 1),
      inrDeposit: 10000,
      usdtBuyPriceInr: 100,
      prices: const {'BTC': 50000, 'ETH': 2500, 'BNB': 500, 'CAKE': 2},
    ),
    _dca(
      id: 'dca-2',
      dateTime: DateTime.utc(2026, 2, 1),
      inrDeposit: 20000,
      usdtBuyPriceInr: 100,
      prices: const {'BTC': 25000, 'ETH': 2000, 'BNB': 400, 'CAKE': 1},
    ),
  ];
}

DcaTransaction _dca({
  required String id,
  required DateTime dateTime,
  required double inrDeposit,
  required double usdtBuyPriceInr,
  required Map<String, double> prices,
}) {
  return DcaService.buildTransaction(
    id: id,
    dateTime: dateTime,
    inrDeposit: inrDeposit,
    usdtBuyPriceInr: usdtBuyPriceInr,
    prices: prices,
  );
}

ProfitBookingTransaction _profitBooking() {
  return ProfitBookingTransaction(
    id: 'sell-1',
    symbol: 'BTC',
    quantitySold: 0.001,
    averageBuyPriceUsed: 30000,
    sellPrice: 80000,
    usdtInrRate: 83,
    sellValueUsdt: 80,
    sellValueInr: 6640,
    realizedProfitLoss: 50,
    dateTime: DateTime.utc(2026, 2, 15),
    note: 'Manual profit booking',
  );
}

CoinPerformanceReport _coin(ReportsAnalyticsSnapshot snapshot, String symbol) {
  return snapshot.coinPerformance.firstWhere((coin) => coin.symbol == symbol);
}

const _currentPrices = {
  'BTC': 100000.0,
  'ETH': 5000.0,
  'BNB': 1000.0,
  'CAKE': 4.0,
};
