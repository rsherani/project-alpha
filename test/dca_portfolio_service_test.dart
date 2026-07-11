import 'package:flutter_test/flutter_test.dart';
import 'package:project_alpha/models/portfolio_model.dart';
import 'package:project_alpha/services/dca_service.dart';
import 'package:project_alpha/services/portfolio_service.dart';
import 'package:project_alpha/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const firstPrices = {
    'BTC': 50000.0,
    'ETH': 2500.0,
    'BNB': 500.0,
    'CAKE': 2.0,
  };

  const secondPrices = {
    'BTC': 25000.0,
    'ETH': 1250.0,
    'BNB': 250.0,
    'CAKE': 1.0,
  };

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.initialize();
    await StorageService.clear();
    await PortfolioService.loadDcaTransactions();
  });

  test('calculates INR to USDT from deposit and buy price', () {
    final totalUsdt = DcaService.calculateTotalUsdt(
      inrDeposit: 8300,
      usdtBuyPriceInr: 83,
    );

    expect(totalUsdt, 100);
  });

  test('allocates total USDT by 50/30/10/10 fixed weights', () {
    final allocations = DcaService.calculateCoinAllocations(
      totalUsdt: 100,
      prices: firstPrices,
    );

    expect(allocations['BTC']!.allocatedUsdt, 50);
    expect(allocations['ETH']!.allocatedUsdt, 30);
    expect(allocations['BNB']!.allocatedUsdt, 10);
    expect(allocations['CAKE']!.allocatedUsdt, 10);
  });

  test('calculates coin quantities from allocation and price snapshot', () {
    final transaction = _transaction(
      id: 'first',
      inrDeposit: 10000,
      usdtBuyPriceInr: 100,
      prices: firstPrices,
    );

    expect(transaction.allocations['BTC']!.quantity, 0.001);
    expect(transaction.allocations['ETH']!.quantity, 0.012);
    expect(transaction.allocations['BNB']!.quantity, 0.02);
    expect(transaction.allocations['CAKE']!.quantity, 5);
  });

  test('aggregates multiple DCA entries and calculates average buy price', () {
    final snapshot = DcaService.buildPortfolioSnapshot(
      transactions: [
        _transaction(id: 'first', prices: firstPrices),
        _transaction(id: 'second', prices: secondPrices),
      ],
      currentPrices: firstPrices,
    );

    final btc = _holding(snapshot, 'BTC');
    final cake = _holding(snapshot, 'CAKE');

    expect(btc.totalInvestment, 100);
    expect(btc.totalQuantity, closeTo(0.003, 0.0000001));
    expect(btc.averageBuyPrice, closeTo(33333.333333, 0.001));
    expect(cake.totalQuantity, 15);
    expect(snapshot.summary.totalDcaEntries, 2);
  });

  test('calculates portfolio value, profit/loss, and ROI percentage', () {
    const doubledPrices = {
      'BTC': 100000.0,
      'ETH': 5000.0,
      'BNB': 1000.0,
      'CAKE': 4.0,
    };

    final snapshot = DcaService.buildPortfolioSnapshot(
      transactions: [_transaction(id: 'first', prices: firstPrices)],
      currentPrices: doubledPrices,
    );

    expect(snapshot.summary.totalUsdtPurchased, 100);
    expect(snapshot.summary.currentPortfolioValue, 200);
    expect(snapshot.summary.totalProfitLoss, 100);
    expect(snapshot.summary.totalRoiPercentage, 100);
  });

  test(
    'updates calculations after editing and deleting transactions',
    () async {
      final first = _transaction(id: 'first', prices: firstPrices);
      final edited = _transaction(
        id: 'first',
        inrDeposit: 20000,
        usdtBuyPriceInr: 100,
        prices: firstPrices,
      );

      await PortfolioService.addDcaTransaction(first);
      await PortfolioService.updateDcaTransaction(edited);

      var snapshot = PortfolioService.buildDcaSnapshot(
        currentPrices: firstPrices,
      );

      expect(snapshot.summary.totalDcaEntries, 1);
      expect(snapshot.summary.totalUsdtPurchased, 200);
      expect(_holding(snapshot, 'BTC').totalInvestment, 100);

      await PortfolioService.deleteDcaTransaction('first');
      await PortfolioService.loadDcaTransactions();
      snapshot = PortfolioService.buildDcaSnapshot(currentPrices: firstPrices);

      expect(snapshot.summary.totalDcaEntries, 0);
      expect(snapshot.summary.totalUsdtPurchased, 0);
      expect(snapshot.holdings, isEmpty);
    },
  );

  test('rejects invalid input and unavailable price data', () {
    expect(
      () => DcaService.calculateTotalUsdt(inrDeposit: 0, usdtBuyPriceInr: 100),
      throwsArgumentError,
    );
    expect(
      () =>
          DcaService.calculateTotalUsdt(inrDeposit: 1000, usdtBuyPriceInr: -1),
      throwsArgumentError,
    );
    expect(
      () => DcaService.buildTransaction(
        inrDeposit: 1000,
        usdtBuyPriceInr: 100,
        prices: {'BTC': 50000, 'ETH': 2500, 'BNB': 0, 'CAKE': 2},
      ),
      throwsArgumentError,
    );
  });
}

DcaTransaction _transaction({
  required String id,
  double inrDeposit = 10000,
  double usdtBuyPriceInr = 100,
  Map<String, double> prices = const {
    'BTC': 50000,
    'ETH': 2500,
    'BNB': 500,
    'CAKE': 2,
  },
}) {
  return DcaService.buildTransaction(
    id: id,
    dateTime: DateTime.utc(2026, 7, 11, 10),
    inrDeposit: inrDeposit,
    usdtBuyPriceInr: usdtBuyPriceInr,
    prices: prices,
  );
}

PortfolioHolding _holding(PortfolioSnapshot snapshot, String symbol) {
  return snapshot.holdings.firstWhere((holding) => holding.symbol == symbol);
}
