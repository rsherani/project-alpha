import '../models/portfolio_model.dart';
import 'dca_service.dart';
import 'storage_service.dart';

class PortfolioService {
  static const String dcaStorageKey = 'portfolio_dca_transactions_v1';
  static const String priceCacheKey = 'portfolio_price_cache_v1';

  static final List<PortfolioModel> _portfolio = [];
  static List<DcaTransaction> _dcaTransactions = [];

  static List<PortfolioModel> get portfolio => _portfolio;
  static List<DcaTransaction> get dcaTransactions =>
      List.unmodifiable(_dcaTransactions);

  static Future<List<DcaTransaction>> loadDcaTransactions() async {
    final rawTransactions = await StorageService.readAsync<List<dynamic>>(
      dcaStorageKey,
    );

    if (rawTransactions == null) {
      _dcaTransactions = [];
      return dcaTransactions;
    }

    _dcaTransactions =
        rawTransactions
            .whereType<Map>()
            .map(
              (item) =>
                  DcaTransaction.fromJson(Map<String, dynamic>.from(item)),
            )
            .where((transaction) => transaction.id.isNotEmpty)
            .toList()
          ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

    return dcaTransactions;
  }

  static Future<void> addDcaTransaction(DcaTransaction transaction) async {
    await loadDcaTransactions();
    _dcaTransactions.removeWhere((item) => item.id == transaction.id);
    _dcaTransactions.add(transaction);
    _sortDcaTransactions();
    await _persistDcaTransactions();
  }

  static Future<void> updateDcaTransaction(DcaTransaction transaction) async {
    await loadDcaTransactions();
    final index = _dcaTransactions.indexWhere(
      (item) => item.id == transaction.id,
    );

    if (index == -1) {
      throw ArgumentError('DCA transaction not found');
    }

    _dcaTransactions[index] = transaction;
    _sortDcaTransactions();
    await _persistDcaTransactions();
  }

  static Future<void> deleteDcaTransaction(String id) async {
    await loadDcaTransactions();
    _dcaTransactions.removeWhere((transaction) => transaction.id == id);
    await _persistDcaTransactions();
  }

  static PortfolioSnapshot buildDcaSnapshot({
    required Map<String, double> currentPrices,
  }) {
    final snapshot = DcaService.buildPortfolioSnapshot(
      transactions: _dcaTransactions,
      currentPrices: currentPrices,
    );
    _syncLegacyPortfolio(snapshot);
    return snapshot;
  }

  static Future<PortfolioSnapshot> loadDcaSnapshot({
    required Map<String, double> currentPrices,
  }) async {
    await loadDcaTransactions();
    return buildDcaSnapshot(currentPrices: currentPrices);
  }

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
    return _portfolio.fold(0, (sum, coin) => sum + coin.totalInvestment);
  }

  static double get currentValue {
    return _portfolio.fold(0, (sum, coin) => sum + coin.currentValue);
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

  static void _sortDcaTransactions() {
    _dcaTransactions.sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  static Future<void> _persistDcaTransactions() async {
    await StorageService.save(
      dcaStorageKey,
      _dcaTransactions.map((transaction) => transaction.toJson()).toList(),
    );
  }

  static void _syncLegacyPortfolio(PortfolioSnapshot snapshot) {
    _portfolio
      ..clear()
      ..addAll(snapshot.holdings.map((holding) => holding.toPortfolioModel()));
  }
}
