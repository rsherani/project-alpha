import 'package:flutter_test/flutter_test.dart';
import 'package:project_alpha/models/portfolio_model.dart';
import 'package:project_alpha/services/dca_service.dart';
import 'package:project_alpha/services/portfolio_service.dart';
import 'package:project_alpha/services/profit_booking_service.dart';
import 'package:project_alpha/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const currentPrices = {
    'BTC': 100000.0,
    'ETH': 5000.0,
    'BNB': 1000.0,
    'CAKE': 4.0,
  };

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.initialize();
    await StorageService.clear();
    await PortfolioService.loadDcaTransactions();
    await ProfitBookingService.loadProfitBookingTransactions();
    await ProfitBookingService.saveSettings(
      const ProfitBookingSettings.defaults(),
    );
  });

  test('calculates realized profit from sell value and average buy cost', () {
    final preview = _preview(
      quantitySold: 0.0005,
      sellPrice: 70000,
      snapshot: _snapshot(currentPrices: currentPrices),
    );

    expect(preview.transaction.sellValueUsdt, 35);
    expect(preview.averageBuyCost, 25);
    expect(preview.transaction.realizedProfitLoss, 10);
  });

  test('calculates remaining quantity after a manual sell', () {
    final preview = _preview(
      quantitySold: 0.0004,
      sellPrice: 60000,
      snapshot: _snapshot(currentPrices: currentPrices),
    );

    expect(preview.remainingQuantity, closeTo(0.0006, 0.00000001));
  });

  test('calculates partial sell stage from ROI', () {
    final stage = ProfitBookingService.stageForRoi(
      50,
      settings: const ProfitBookingSettings.defaults(),
    );

    expect(stage.signal, 'PARTIAL SELL');
    expect(stage.suggestedSellPercentage, 10);
  });

  test('aggregates multiple sell transactions by coin', () {
    final first = _preview(
      id: 'first',
      quantitySold: 0.0002,
      sellPrice: 70000,
      snapshot: _snapshot(currentPrices: currentPrices),
    ).transaction;
    final second = _preview(
      id: 'second',
      quantitySold: 0.0003,
      sellPrice: 80000,
      snapshot: _snapshot(currentPrices: currentPrices),
      existing: [first],
    ).transaction;

    expect(
      ProfitBookingService.quantitySoldFor('BTC', [first, second]),
      closeTo(0.0005, 0.00000001),
    );
    expect(
      ProfitBookingService.realizedProfitFor('BTC', [first, second]),
      closeTo(13, 0.00000001),
    );
  });

  test('recalculates after editing a sell transaction', () async {
    final first = _preview(
      id: 'sell-1',
      quantitySold: 0.0002,
      sellPrice: 70000,
      snapshot: _snapshot(currentPrices: currentPrices),
    ).transaction;
    await ProfitBookingService.addProfitBookingTransaction(first);

    final edited = _preview(
      id: 'sell-1',
      quantitySold: 0.0004,
      sellPrice: 80000,
      snapshot: _snapshot(currentPrices: currentPrices),
      existing: ProfitBookingService.profitBookings,
      editingId: 'sell-1',
    ).transaction;
    await ProfitBookingService.updateProfitBookingTransaction(edited);

    final loaded = await ProfitBookingService.loadProfitBookingTransactions();
    expect(loaded.single.quantitySold, closeTo(0.0004, 0.00000001));
    expect(loaded.single.realizedProfitLoss, closeTo(12, 0.00000001));
  });

  test('recalculates after deleting a sell transaction', () async {
    final first = _preview(
      id: 'sell-1',
      quantitySold: 0.0002,
      sellPrice: 70000,
      snapshot: _snapshot(currentPrices: currentPrices),
    ).transaction;
    await ProfitBookingService.addProfitBookingTransaction(first);
    await ProfitBookingService.deleteProfitBookingTransaction('sell-1');

    final loaded = await ProfitBookingService.loadProfitBookingTransactions();
    expect(loaded, isEmpty);
  });

  test('prevents overselling more than available quantity', () {
    expect(
      () => _preview(
        quantitySold: 0.002,
        sellPrice: 70000,
        snapshot: _snapshot(currentPrices: currentPrices),
      ),
      throwsArgumentError,
    );
  });

  test('calculates ROI-based stage boundaries', () {
    const settings = ProfitBookingSettings.defaults();

    expect(
      ProfitBookingService.stageForRoi(10, settings: settings).signal,
      'HOLD',
    );
    expect(
      ProfitBookingService.stageForRoi(25, settings: settings).signal,
      'WATCH',
    );
    expect(
      ProfitBookingService.stageForRoi(130, settings: settings).signal,
      'STRONG PROFIT BOOKING',
    );
  });

  test('calculates risk-adjusted exit signal from market inputs', () {
    final decision = ProfitBookingService.calculateRiskAdjustedSignal(
      portfolioRoi: 50,
      maxCoinRoi: 80,
      aiScore: 25,
      fearGreed: 85,
      btcDominance: 60,
      marketTrendScore: 20,
      bitcoinCycleScore: 30,
      smartMoneyScore: 30,
      maxAllocationDeviation: 25,
      settings: const ProfitBookingSettings.defaults(),
    );

    expect(decision.signal, 'EXIT');
    expect(decision.riskLevel, 'EXTREME');
  });

  test('calculates suggested sell percentage from configured plan', () {
    const settings = ProfitBookingSettings(
      sellPercent40To75: 12,
      sellPercent75To120: 18,
      sellPercent120To200: 24,
      sellPercentAbove200: 30,
    );

    final stage = ProfitBookingService.stageForRoi(90, settings: settings);

    expect(stage.suggestedSellPercentage, 18);
  });

  test('calculates remaining portfolio value after partial sell', () {
    final snapshot = _snapshot(currentPrices: currentPrices);
    final sell = _preview(
      quantitySold: 0.0005,
      sellPrice: 70000,
      snapshot: snapshot,
    ).transaction;

    final exitSnapshot = ProfitBookingService.buildExitSnapshot(
      portfolioSnapshot: snapshot,
      profitBookings: [sell],
      settings: const ProfitBookingSettings.defaults(),
    );

    expect(exitSnapshot.summary.remainingPortfolioValue, closeTo(150, 0.001));
    expect(exitSnapshot.summary.realizedProfit, 10);
  });

  test('rejects invalid profit booking inputs', () {
    expect(
      () => _preview(
        quantitySold: 0,
        sellPrice: 70000,
        snapshot: _snapshot(currentPrices: currentPrices),
      ),
      throwsArgumentError,
    );
    expect(
      () => _preview(
        quantitySold: 0.0001,
        sellPrice: -1,
        snapshot: _snapshot(currentPrices: currentPrices),
      ),
      throwsArgumentError,
    );
  });

  test('serializes and deserializes persistent JSON', () {
    final transaction = _preview(
      id: 'json',
      quantitySold: 0.0005,
      sellPrice: 70000,
      snapshot: _snapshot(currentPrices: currentPrices),
    ).transaction;

    final parsed = ProfitBookingTransaction.fromJson(transaction.toJson());

    expect(parsed.id, transaction.id);
    expect(parsed.symbol, 'BTC');
    expect(parsed.realizedProfitLoss, transaction.realizedProfitLoss);
  });

  test('does not execute or store automatic sell transactions', () async {
    final snapshot = ProfitBookingService.buildExitSnapshot(
      portfolioSnapshot: _snapshot(currentPrices: currentPrices),
      profitBookings: const [],
      settings: const ProfitBookingSettings.defaults(),
    );

    final loaded = await ProfitBookingService.loadProfitBookingTransactions();

    expect(
      snapshot.recommendations.any((item) => item.suggestedSellQuantity > 0),
      isTrue,
    );
    expect(loaded, isEmpty);
  });
}

PortfolioSnapshot _snapshot({
  Map<String, double> currentPrices = const {
    'BTC': 100000,
    'ETH': 5000,
    'BNB': 1000,
    'CAKE': 4,
  },
}) {
  return DcaService.buildPortfolioSnapshot(
    transactions: [
      DcaService.buildTransaction(
        id: 'dca-1',
        dateTime: DateTime.utc(2026, 7, 12, 10),
        inrDeposit: 10000,
        usdtBuyPriceInr: 100,
        prices: const {'BTC': 50000, 'ETH': 2500, 'BNB': 500, 'CAKE': 2},
      ),
    ],
    currentPrices: currentPrices,
  );
}

ProfitBookingPreview _preview({
  String id = 'sell-1',
  double quantitySold = 0.0005,
  double sellPrice = 70000,
  required PortfolioSnapshot snapshot,
  List<ProfitBookingTransaction> existing = const [],
  String editingId = '',
}) {
  return ProfitBookingService.buildPreview(
    id: id,
    dateTime: DateTime.utc(2026, 7, 12, 11),
    symbol: 'BTC',
    quantitySold: quantitySold,
    sellPrice: sellPrice,
    usdtInrRate: 83,
    portfolioSnapshot: snapshot,
    existingTransactions: existing,
    editingTransactionId: editingId,
  );
}
