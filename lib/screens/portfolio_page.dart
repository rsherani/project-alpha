import 'package:flutter/material.dart';

import '../models/coin_model.dart';
import '../models/portfolio_model.dart';
import '../services/crypto_service.dart';
import '../services/dca_service.dart';
import '../services/market_service.dart';
import '../services/portfolio_service.dart';
import '../services/storage_service.dart';
import '../utils/app_colors.dart';
import '../utils/formatter.dart';

enum _PriceStatus { live, cached, unavailable }

class PortfolioPage extends StatefulWidget {
  const PortfolioPage({super.key});

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  static const String _priceCacheKey = 'portfolio_price_cache_v1';

  final TextEditingController _inrController = TextEditingController();
  final TextEditingController _usdtPriceController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<CoinModel> _coins = [];
  List<DcaTransaction> _transactions = [];
  PortfolioSnapshot _snapshot = PortfolioSnapshot.empty;

  bool _isLoading = true;
  bool _isRefreshingPrices = false;
  bool _isSaving = false;
  String? _priceMessage;
  String? _formMessage;
  DateTime? _priceUpdatedAt;
  _PriceStatus _priceStatus = _PriceStatus.unavailable;
  DcaTransaction? _editingTransaction;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _inrController.dispose();
    _usdtPriceController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoading = true;
      _priceMessage = null;
    });

    final transactions = await PortfolioService.loadDcaTransactions();
    if (!mounted) return;

    setState(() {
      _transactions = transactions;
    });

    await _loadPrices(showLoader: false);

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _rebuildSnapshot();
    });
  }

  Future<void> _loadPrices({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        _isRefreshingPrices = true;
        _priceMessage = null;
      });
    }

    try {
      final result = await CryptoService.getMarketData();
      final requiredCoins = _requiredCoinsFrom(result);
      final prices = _priceMapFromCoins(requiredCoins);

      if (!_hasValidRequiredPrices(prices)) {
        throw Exception('Required coin prices were unavailable');
      }

      final updatedAt = _latestCoinUpdate(requiredCoins) ?? DateTime.now();
      await StorageService.save(_priceCacheKey, {
        'source': DcaService.priceSourceName,
        'lastUpdated': updatedAt.toIso8601String(),
        'coins': requiredCoins.map((coin) => coin.toJson()).toList(),
      });

      MarketService.updatePrices(
        btc: prices['BTC']!,
        eth: prices['ETH']!,
        bnb: prices['BNB']!,
        cake: prices['CAKE']!,
        btcChange: requiredCoins
            .firstWhere((coin) => coin.symbol.toUpperCase() == 'BTC')
            .priceChange24h,
        ethChange: requiredCoins
            .firstWhere((coin) => coin.symbol.toUpperCase() == 'ETH')
            .priceChange24h,
        bnbChange: requiredCoins
            .firstWhere((coin) => coin.symbol.toUpperCase() == 'BNB')
            .priceChange24h,
        cakeChange: requiredCoins
            .firstWhere((coin) => coin.symbol.toUpperCase() == 'CAKE')
            .priceChange24h,
        updatedAt: updatedAt,
      );

      if (!mounted) return;
      setState(() {
        _coins = requiredCoins;
        _priceStatus = _PriceStatus.live;
        _priceUpdatedAt = updatedAt;
        _priceMessage = null;
        _isRefreshingPrices = false;
        _rebuildSnapshot();
      });
    } catch (_) {
      final loadedCache = await _loadCachedPrices();

      if (!mounted) return;
      setState(() {
        _priceStatus = loadedCache
            ? _PriceStatus.cached
            : _PriceStatus.unavailable;
        _priceMessage = loadedCache
            ? 'Live prices are unavailable. Showing cached prices; retry before saving a new purchase.'
            : 'Live prices are unavailable. Retry before saving a new purchase.';
        _isRefreshingPrices = false;
        _rebuildSnapshot();
      });
    }
  }

  Future<bool> _loadCachedPrices() async {
    final cached = await StorageService.readAsync<Map<String, dynamic>>(
      _priceCacheKey,
    );

    if (cached == null) {
      _coins = [];
      _priceUpdatedAt = null;
      return false;
    }

    final rawCoins = cached['coins'];
    if (rawCoins is! List) {
      _coins = [];
      _priceUpdatedAt = null;
      return false;
    }

    final cachedCoins = rawCoins
        .whereType<Map>()
        .map((coin) => CoinModel.fromJson(Map<String, dynamic>.from(coin)))
        .toList();
    final requiredCoins = _requiredCoinsFrom(cachedCoins);

    if (!_hasValidRequiredPrices(_priceMapFromCoins(requiredCoins))) {
      _coins = [];
      _priceUpdatedAt = null;
      return false;
    }

    _coins = requiredCoins;
    _priceUpdatedAt = DateTime.tryParse(
      cached['lastUpdated']?.toString() ?? '',
    );

    return true;
  }

  Future<void> _saveDcaEntry() async {
    if (_isSaving) return;

    final inrDeposit = _parsePositive(_inrController.text);
    final usdtBuyPrice = _parsePositive(_usdtPriceController.text);

    if (inrDeposit == null || usdtBuyPrice == null) {
      setState(() {
        _formMessage =
            'Enter a valid INR deposit and USDT buy price greater than zero.';
      });
      return;
    }

    final isEditing = _editingTransaction != null;
    final prices = isEditing
        ? _editingTransaction!.priceSnapshot
        : _currentPriceMap;

    if (!isEditing && _priceStatus != _PriceStatus.live) {
      setState(() {
        _formMessage =
            'Retry live prices before saving. Cached or unavailable prices cannot create a new DCA entry.';
      });
      return;
    }

    if (!_hasValidRequiredPrices(prices)) {
      setState(() {
        _formMessage =
            'BTC, ETH, BNB, and CAKE prices must all be available before saving.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _formMessage = null;
    });

    try {
      final transaction = DcaService.buildTransaction(
        id: _editingTransaction?.id,
        dateTime: _editingTransaction?.dateTime,
        inrDeposit: inrDeposit,
        usdtBuyPriceInr: usdtBuyPrice,
        prices: prices,
      );

      if (isEditing) {
        await PortfolioService.updateDcaTransaction(transaction);
      } else {
        await PortfolioService.addDcaTransaction(transaction);
      }

      final transactions = await PortfolioService.loadDcaTransactions();

      if (!mounted) return;
      setState(() {
        _transactions = transactions;
        _editingTransaction = null;
        _inrController.clear();
        _usdtPriceController.clear();
        _formMessage = isEditing
            ? 'DCA entry updated successfully.'
            : 'DCA entry saved successfully.';
        _isSaving = false;
        _rebuildSnapshot();
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _formMessage = error.toString();
        _isSaving = false;
      });
    }
  }

  Future<void> _confirmDelete(DcaTransaction transaction) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          title: const Text('Delete DCA entry?'),
          content: Text(
            'This will remove the ${Formatter.dateTime(transaction.dateTime)} transaction from your portfolio history.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.pop(context, true),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) return;

    await PortfolioService.deleteDcaTransaction(transaction.id);
    final transactions = await PortfolioService.loadDcaTransactions();

    if (!mounted) return;
    setState(() {
      _transactions = transactions;
      if (_editingTransaction?.id == transaction.id) {
        _cancelEdit();
      }
      _formMessage = 'DCA entry deleted.';
      _rebuildSnapshot();
    });
  }

  void _startEdit(DcaTransaction transaction) {
    setState(() {
      _editingTransaction = transaction;
      _inrController.text = transaction.inrDeposit.toStringAsFixed(2);
      _usdtPriceController.text = transaction.usdtBuyPriceInr.toStringAsFixed(
        2,
      );
      _formMessage =
          'Editing saved entry with its original verified price snapshot.';
    });

    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _cancelEdit() {
    _editingTransaction = null;
    _inrController.clear();
    _usdtPriceController.clear();
    _formMessage = null;
  }

  void _rebuildSnapshot() {
    _snapshot = PortfolioService.buildDcaSnapshot(
      currentPrices: _currentPriceMap,
    );
  }

  List<CoinModel> _requiredCoinsFrom(List<CoinModel> coins) {
    final coinsBySymbol = {
      for (final coin in coins) coin.symbol.toUpperCase(): coin,
    };

    return DcaService.fixedAllocations.keys
        .where((symbol) => coinsBySymbol.containsKey(symbol))
        .map((symbol) => coinsBySymbol[symbol]!)
        .toList();
  }

  DateTime? _latestCoinUpdate(List<CoinModel> coins) {
    DateTime? latest;

    for (final coin in coins) {
      final parsed = DateTime.tryParse(coin.lastUpdated);
      if (parsed == null) continue;

      if (latest == null || parsed.isAfter(latest)) {
        latest = parsed;
      }
    }

    return latest?.toLocal();
  }

  Map<String, double> _priceMapFromCoins(List<CoinModel> coins) {
    return {
      for (final coin in coins) coin.symbol.toUpperCase(): coin.currentPrice,
    };
  }

  Map<String, double> get _currentPriceMap => _priceMapFromCoins(_coins);

  bool _hasValidRequiredPrices(Map<String, double> prices) {
    return DcaService.fixedAllocations.keys.every((symbol) {
      final price = prices[symbol];
      return price != null && price > 0 && !price.isNaN && !price.isInfinite;
    });
  }

  double? _parsePositive(String value) {
    final parsed = double.tryParse(value.replaceAll(',', '').trim());
    if (parsed == null || parsed <= 0 || parsed.isNaN || parsed.isInfinite) {
      return null;
    }

    return parsed;
  }

  DcaTransaction? _previewTransaction() {
    final inrDeposit = _parsePositive(_inrController.text);
    final usdtBuyPrice = _parsePositive(_usdtPriceController.text);

    if (inrDeposit == null || usdtBuyPrice == null) {
      return null;
    }

    final prices = _editingTransaction?.priceSnapshot ?? _currentPriceMap;
    if (!_hasValidRequiredPrices(prices)) {
      return null;
    }

    try {
      return DcaService.buildTransaction(
        id: _editingTransaction?.id,
        dateTime: _editingTransaction?.dateTime,
        inrDeposit: inrDeposit,
        usdtBuyPriceInr: usdtBuyPrice,
        prices: prices,
      );
    } catch (_) {
      return null;
    }
  }

  String get _priceStatusLabel {
    switch (_priceStatus) {
      case _PriceStatus.live:
        return 'Live';
      case _PriceStatus.cached:
        return 'Cached';
      case _PriceStatus.unavailable:
        return 'Unavailable';
    }
  }

  Color get _priceStatusColor {
    switch (_priceStatus) {
      case _PriceStatus.live:
        return AppColors.success;
      case _PriceStatus.cached:
        return AppColors.warning;
      case _PriceStatus.unavailable:
        return AppColors.danger;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Portfolio + DCA Engine'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Retry live prices',
            onPressed: _isRefreshingPrices
                ? null
                : () => _loadPrices(showLoader: true),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading ? _buildLoadingState() : _buildPortfolioBody(),
    );
  }

  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildPortfolioBody() {
    return RefreshIndicator(
      onRefresh: () => _loadPrices(showLoader: false),
      child: ListView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          _buildPriceStatusBanner(),
          const SizedBox(height: 16),
          _buildPortfolioSummary(),
          const SizedBox(height: 16),
          _buildDcaEntrySection(),
          const SizedBox(height: 16),
          _buildHoldingsSection(),
          const SizedBox(height: 16),
          _buildAllocationBreakdown(),
          const SizedBox(height: 16),
          _buildHistorySection(),
          const SizedBox(height: 16),
          _buildProfitLossSection(),
          const SizedBox(height: 16),
          _buildAveragePriceSection(),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildPriceStatusBanner() {
    final updatedText = _priceUpdatedAt == null
        ? 'Last updated: unavailable'
        : 'Last updated: ${Formatter.dateTime(_priceUpdatedAt!)}';

    return Card(
      color: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _priceStatus == _PriceStatus.live
                      ? Icons.cloud_done
                      : Icons.cloud_off,
                  color: _priceStatusColor,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Price Status: $_priceStatusLabel',
                    style: TextStyle(
                      color: _priceStatusColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (_isRefreshingPrices)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Source: ${DcaService.priceSourceName}',
              style: const TextStyle(color: AppColors.subText),
            ),
            const SizedBox(height: 4),
            Text(updatedText, style: const TextStyle(color: AppColors.subText)),
            if (_priceMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _priceMessage!,
                style: const TextStyle(color: AppColors.warning, height: 1.35),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPortfolioSummary() {
    final summary = _snapshot.summary;
    final profitColor = summary.totalProfitLoss >= 0
        ? AppColors.success
        : AppColors.danger;

    return _buildSection(
      title: 'Portfolio Summary',
      icon: Icons.account_balance_wallet,
      child: _buildResponsiveMetrics([
        _Metric(
          'Total INR Investment',
          Formatter.inr(summary.totalInrInvestment),
        ),
        _Metric(
          'Total USDT Purchased',
          Formatter.usdt(summary.totalUsdtPurchased),
        ),
        _Metric(
          'Current Portfolio Value',
          Formatter.usdt(summary.currentPortfolioValue),
        ),
        _Metric(
          'Total Profit/Loss',
          Formatter.signedUsdt(summary.totalProfitLoss),
          color: profitColor,
        ),
        _Metric(
          'Total ROI',
          Formatter.signedPercent(summary.totalRoiPercentage),
          color: profitColor,
        ),
        _Metric('DCA Entries', summary.totalDcaEntries.toString()),
      ]),
    );
  }

  Widget _buildDcaEntrySection() {
    final preview = _previewTransaction();
    final isEditing = _editingTransaction != null;

    return _buildSection(
      title: isEditing ? 'Edit DCA Entry' : 'New DCA Entry',
      icon: isEditing ? Icons.edit_note : Icons.add_chart,
      trailing: isEditing
          ? TextButton.icon(
              onPressed: () {
                setState(_cancelEdit);
              },
              icon: const Icon(Icons.close),
              label: const Text('Cancel'),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 620;
              final fields = [
                Expanded(
                  child: _buildAmountField(
                    controller: _inrController,
                    label: 'INR Deposit Amount',
                    prefix: 'INR',
                  ),
                ),
                SizedBox(width: isWide ? 12 : 0, height: isWide ? 0 : 12),
                Expanded(
                  child: _buildAmountField(
                    controller: _usdtPriceController,
                    label: 'USDT Buy Price in INR',
                    prefix: 'INR',
                  ),
                ),
              ];

              if (isWide) {
                return Row(children: fields);
              }

              return Column(children: fields);
            },
          ),
          const SizedBox(height: 18),
          _buildLivePricesPreview(isEditing),
          const SizedBox(height: 18),
          _buildAllocationPreview(preview),
          if (_formMessage != null) ...[
            const SizedBox(height: 14),
            Text(
              _formMessage!,
              style: TextStyle(
                color:
                    _formMessage!.contains('success') ||
                        _formMessage!.contains('deleted') ||
                        _formMessage!.contains('updated')
                    ? AppColors.success
                    : AppColors.warning,
                height: 1.35,
              ),
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _isSaving ? null : _saveDcaEntry,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(isEditing ? Icons.save_as : Icons.save),
              label: Text(isEditing ? 'Update DCA Entry' : 'Save DCA Entry'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountField({
    required TextEditingController controller,
    required String label,
    required String prefix,
  }) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (_) {
        setState(() {
          _formMessage = null;
        });
      },
      decoration: InputDecoration(
        labelText: label,
        prefixText: '$prefix ',
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  Widget _buildLivePricesPreview(bool isEditing) {
    final prices = isEditing
        ? _editingTransaction!.priceSnapshot
        : _currentPriceMap;
    final subtitle = isEditing
        ? 'Using the saved verified price snapshot for this transaction.'
        : 'New entries require Live status before saving.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Live Prices Preview',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(color: AppColors.subText, height: 1.35),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: DcaService.fixedAllocations.keys.map((symbol) {
            final price = prices[symbol];
            final color = _coinColor(symbol);

            return Container(
              width: 150,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    symbol,
                    style: TextStyle(color: color, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    price == null ? 'Unavailable' : Formatter.usdtPrice(price),
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildAllocationPreview(DcaTransaction? preview) {
    if (preview == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white12),
        ),
        child: const Text(
          'Allocation preview appears after valid INR, USDT rate, and coin prices are available.',
          style: TextStyle(color: AppColors.subText, height: 1.35),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Allocation Preview',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Total USDT Purchased: ${Formatter.usdt(preview.totalUsdt)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Column(
          children: DcaService.fixedAllocations.keys.map((symbol) {
            final entry = preview.allocations[symbol]!;

            return _buildDataRow(
              leading: symbol,
              middle:
                  '${entry.allocationPercent.toStringAsFixed(0)}% allocation',
              trailing:
                  '${Formatter.usdt(entry.allocatedUsdt)} / ${Formatter.cryptoQuantity(entry.quantity)}',
              color: _coinColor(symbol),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildHoldingsSection() {
    if (_transactions.isEmpty) {
      return _buildSection(
        title: 'Coin-wise Holdings',
        icon: Icons.pie_chart,
        child: const Text(
          'No DCA entries saved yet.',
          style: TextStyle(color: AppColors.subText),
        ),
      );
    }

    return _buildSection(
      title: 'Coin-wise Holdings',
      icon: Icons.pie_chart,
      child: Column(
        children: _snapshot.holdings.map((holding) {
          final profitColor = holding.profitLoss >= 0
              ? AppColors.success
              : AppColors.danger;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: _coinColor(
                        holding.symbol,
                      ).withValues(alpha: 0.18),
                      child: Text(
                        holding.symbol.substring(0, 1),
                        style: TextStyle(
                          color: _coinColor(holding.symbol),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        holding.symbol,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      Formatter.signedPercent(holding.roiPercentage),
                      style: TextStyle(
                        color: profitColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _buildResponsiveMetrics([
                  _Metric(
                    'Total Investment',
                    Formatter.usdt(holding.totalInvestment),
                  ),
                  _Metric(
                    'Total Quantity',
                    Formatter.cryptoQuantity(holding.totalQuantity),
                  ),
                  _Metric(
                    'Average Buy Price',
                    Formatter.usdtPrice(holding.averageBuyPrice),
                  ),
                  _Metric(
                    'Current Price',
                    Formatter.usdtPrice(holding.currentPrice),
                  ),
                  _Metric(
                    'Current Value',
                    Formatter.usdt(holding.currentPortfolioValue),
                  ),
                  _Metric(
                    'Profit/Loss',
                    Formatter.signedUsdt(holding.profitLoss),
                    color: profitColor,
                  ),
                  _Metric(
                    'Current Allocation',
                    '${holding.currentAllocationPercentage.toStringAsFixed(2)}%',
                  ),
                ]),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAllocationBreakdown() {
    return _buildSection(
      title: 'Allocation Breakdown',
      icon: Icons.donut_large,
      child: Column(
        children: DcaService.fixedAllocations.keys.map((symbol) {
          final holding = _snapshot.holdings.where(
            (item) => item.symbol == symbol,
          );
          final currentAllocation = holding.isEmpty
              ? 0.0
              : holding.first.currentAllocationPercentage;
          final targetAllocation =
              (DcaService.fixedAllocations[symbol] ?? 0) * 100;

          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$symbol target ${targetAllocation.toStringAsFixed(0)}%',
                        style: TextStyle(
                          color: _coinColor(symbol),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      'Current ${currentAllocation.toStringAsFixed(2)}%',
                      style: const TextStyle(color: AppColors.subText),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: (currentAllocation / 100).clamp(0.0, 1.0).toDouble(),
                    minHeight: 10,
                    backgroundColor: AppColors.background,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _coinColor(symbol),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildHistorySection() {
    return _buildSection(
      title: 'DCA Transaction History',
      icon: Icons.history,
      child: _transactions.isEmpty
          ? const Text(
              'Saved DCA transactions will appear here.',
              style: TextStyle(color: AppColors.subText),
            )
          : Column(
              children: _transactions.map((transaction) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Material(
                    color: AppColors.background,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: Colors.white12),
                    ),
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(horizontal: 14),
                      childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                      title: Text(
                        Formatter.dateTime(transaction.dateTime),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${Formatter.inr(transaction.inrDeposit)} -> ${Formatter.usdt(transaction.totalUsdt)}',
                      ),
                      trailing: Wrap(
                        spacing: 4,
                        children: [
                          IconButton(
                            tooltip: 'Edit DCA entry',
                            onPressed: () => _startEdit(transaction),
                            icon: const Icon(Icons.edit),
                          ),
                          IconButton(
                            tooltip: 'Delete DCA entry',
                            onPressed: () => _confirmDelete(transaction),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                      children: [
                        _buildDataRow(
                          leading: 'USDT Buy Price',
                          middle: 'INR rate',
                          trailing: Formatter.inr(transaction.usdtBuyPriceInr),
                        ),
                        const SizedBox(height: 8),
                        ...DcaService.fixedAllocations.keys.map((symbol) {
                          final entry = transaction.allocations[symbol]!;
                          return _buildDataRow(
                            leading: symbol,
                            middle:
                                '${Formatter.usdt(entry.allocatedUsdt)} at ${Formatter.usdtPrice(entry.priceSnapshot)}',
                            trailing: Formatter.cryptoQuantity(entry.quantity),
                            color: _coinColor(symbol),
                          );
                        }),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
    );
  }

  Widget _buildProfitLossSection() {
    final summary = _snapshot.summary;
    final profitColor = summary.totalProfitLoss >= 0
        ? AppColors.success
        : AppColors.danger;

    return _buildSection(
      title: 'Profit/Loss and ROI',
      icon: Icons.show_chart,
      child: Column(
        children: [
          _buildResponsiveMetrics([
            _Metric(
              'Total Profit/Loss',
              Formatter.signedUsdt(summary.totalProfitLoss),
              color: profitColor,
            ),
            _Metric(
              'Total ROI',
              Formatter.signedPercent(summary.totalRoiPercentage),
              color: profitColor,
            ),
            _Metric(
              'Current Value',
              Formatter.usdt(summary.currentPortfolioValue),
            ),
          ]),
          const SizedBox(height: 12),
          ..._snapshot.holdings.map((holding) {
            final color = holding.profitLoss >= 0
                ? AppColors.success
                : AppColors.danger;

            return _buildDataRow(
              leading: holding.symbol,
              middle: Formatter.signedUsdt(holding.profitLoss),
              trailing: Formatter.signedPercent(holding.roiPercentage),
              color: color,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildAveragePriceSection() {
    return _buildSection(
      title: 'Average Price per coin',
      icon: Icons.price_check,
      child: _snapshot.holdings.isEmpty
          ? const Text(
              'Average buy prices will be calculated after the first DCA entry.',
              style: TextStyle(color: AppColors.subText),
            )
          : Column(
              children: _snapshot.holdings.map((holding) {
                return _buildDataRow(
                  leading: holding.symbol,
                  middle:
                      'Quantity ${Formatter.cryptoQuantity(holding.totalQuantity)}',
                  trailing: Formatter.usdtPrice(holding.averageBuyPrice),
                  color: _coinColor(holding.symbol),
                );
              }).toList(),
            ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
    Widget? trailing,
  }) {
    return Card(
      color: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildResponsiveMetrics(List<_Metric> metrics) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 860
            ? 3
            : constraints.maxWidth >= 560
            ? 2
            : 1;
        final spacing = columns == 1 ? 0.0 : 10.0;
        final itemWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: 10,
          children: metrics.map((metric) {
            return SizedBox(
              width: itemWidth,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      metric.label,
                      style: const TextStyle(
                        color: AppColors.subText,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      metric.value,
                      style: TextStyle(
                        color: metric.color ?? AppColors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildDataRow({
    required String leading,
    required String middle,
    required String trailing,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Text(
              leading,
              style: TextStyle(
                color: color ?? AppColors.text,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(
              middle,
              style: const TextStyle(color: AppColors.subText),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              trailing,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Color _coinColor(String symbol) {
    switch (symbol) {
      case 'BTC':
        return AppColors.bitcoin;
      case 'ETH':
        return AppColors.ethereum;
      case 'BNB':
        return AppColors.bnb;
      case 'CAKE':
        return AppColors.cake;
      default:
        return AppColors.primary;
    }
  }
}

class _Metric {
  final String label;
  final String value;
  final Color? color;

  const _Metric(this.label, this.value, {this.color});
}
