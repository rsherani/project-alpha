import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/ai_score_model.dart';
import '../models/coin_model.dart';
import '../services/analytics_service.dart';
import '../services/crypto_service.dart';
import '../services/dca_service.dart';
import '../services/decision_engine_service.dart';
import '../services/portfolio_service.dart';
import '../services/storage_service.dart';
import '../utils/app_colors.dart';
import '../utils/formatter.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  ReportsDateFilter _filter = const ReportsDateFilter.allTime();
  ReportsAnalyticsSnapshot? _snapshot;
  AiDecisionResult? _aiDecision;
  List<CoinModel> _coins = [];
  DateTime? _priceUpdatedAt;
  String _priceStatus = 'Unavailable';
  String _priceSource = DcaService.priceSourceName;
  String? _errorMessage;
  bool _isLoading = true;
  bool _isRefreshing = false;
  DateTime? _customStartDate;
  DateTime? _customEndDate;

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport({bool refresh = false}) async {
    setState(() {
      _isLoading = !refresh && _snapshot == null;
      _isRefreshing = refresh;
      _errorMessage = null;
    });

    try {
      await _loadPrices();
      await _loadAiDecision();
      await _rebuildSnapshot();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isRefreshing = false;
        });
      }
    }
  }

  Future<void> _loadPrices() async {
    try {
      final result = await CryptoService.getMarketData();
      final requiredCoins = _requiredCoinsFrom(result);
      final prices = _priceMapFromCoins(requiredCoins);

      if (!_hasValidRequiredPrices(prices)) {
        throw Exception('Required prices unavailable');
      }

      final updatedAt = _latestCoinUpdate(requiredCoins) ?? DateTime.now();
      await StorageService.save(PortfolioService.priceCacheKey, {
        'source': DcaService.priceSourceName,
        'lastUpdated': updatedAt.toIso8601String(),
        'coins': requiredCoins.map((coin) => coin.toJson()).toList(),
      });

      _coins = requiredCoins;
      _priceStatus = 'Live';
      _priceSource = DcaService.priceSourceName;
      _priceUpdatedAt = updatedAt;
    } catch (_) {
      final loadedCache = await _loadCachedPrices();
      if (!loadedCache) {
        _coins = [];
        _priceStatus = 'Unavailable';
        _priceUpdatedAt = null;
      }
    }
  }

  Future<bool> _loadCachedPrices() async {
    final cached = await StorageService.readAsync<Map<String, dynamic>>(
      PortfolioService.priceCacheKey,
    );

    if (cached == null) {
      return false;
    }

    final rawCoins = cached['coins'];
    if (rawCoins is! List) {
      return false;
    }

    final cachedCoins = rawCoins
        .whereType<Map>()
        .map((coin) => CoinModel.fromJson(Map<String, dynamic>.from(coin)))
        .toList();
    final requiredCoins = _requiredCoinsFrom(cachedCoins);
    final prices = _priceMapFromCoins(requiredCoins);

    if (!_hasValidRequiredPrices(prices)) {
      return false;
    }

    _coins = requiredCoins;
    _priceStatus = 'Cached';
    _priceSource = cached['source']?.toString() ?? DcaService.priceSourceName;
    _priceUpdatedAt = DateTime.tryParse(
      cached['lastUpdated']?.toString() ?? '',
    )?.toLocal();
    return true;
  }

  Future<void> _loadAiDecision() async {
    try {
      _aiDecision = await DecisionEngineService.loadLiveDecision();
    } catch (_) {
      _aiDecision = DecisionEngineService.cachedResult;
    }
  }

  Future<void> _rebuildSnapshot() async {
    final snapshot = await AnalyticsService.loadStoredSnapshot(
      filter: _filter,
      currentPrices: _currentPriceMap,
      priceStatus: _priceStatus,
      priceSource: _priceSource,
      priceUpdatedAt: _priceUpdatedAt,
      aiDecision: _aiDecision,
    );

    if (!mounted) return;
    setState(() {
      _snapshot = snapshot;
    });
  }

  Future<void> _applyFilter(ReportsDateFilter filter) async {
    setState(() {
      _filter = filter;
      _errorMessage = null;
    });
    await _rebuildSnapshot();
  }

  Future<void> _pickCustomDate({required bool isStart}) async {
    final now = DateTime.now();
    final fallbackStart =
        _customStartDate ?? DateTime(now.year, now.month - 1, now.day);
    final fallbackEnd = _customEndDate ?? now;
    final initialDate = isStart ? fallbackStart : fallbackEnd;
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: now.add(const Duration(days: 1)),
    );

    if (picked == null) return;

    var start = isStart ? picked : fallbackStart;
    var end = isStart ? fallbackEnd : picked;
    if (start.isAfter(end)) {
      final swap = start;
      start = end;
      end = swap;
    }

    _customStartDate = start;
    _customEndDate = DateTime(end.year, end.month, end.day, 23, 59, 59);
    await _applyFilter(
      ReportsDateFilter.custom(
        startDate: _customStartDate!,
        endDate: _customEndDate!,
      ),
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

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Reports + Analytics'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Refresh reports',
            onPressed: _isRefreshing ? null : () => _loadReport(refresh: true),
            icon: _isRefreshing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : snapshot == null
          ? _buildErrorState()
          : RefreshIndicator(
              onRefresh: () => _loadReport(refresh: true),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_errorMessage != null) ...[
                    _buildInlineMessage(_errorMessage!),
                    const SizedBox(height: 16),
                  ],
                  _buildFilterSection(),
                  const SizedBox(height: 16),
                  _buildSourceBanner(snapshot),
                  const SizedBox(height: 16),
                  _buildExecutiveSummary(snapshot),
                  const SizedBox(height: 16),
                  _buildPortfolioGrowthChart(snapshot),
                  const SizedBox(height: 16),
                  _buildMonthlyPerformance(snapshot),
                  const SizedBox(height: 16),
                  _buildCoinPerformance(snapshot),
                  const SizedBox(height: 16),
                  _buildAllocationAnalytics(snapshot),
                  const SizedBox(height: 16),
                  _buildProfitBookingAnalytics(snapshot),
                  const SizedBox(height: 16),
                  _buildDcaHistoryAnalytics(snapshot),
                  const SizedBox(height: 16),
                  _buildAiRiskSummary(snapshot),
                  const SizedBox(height: 16),
                  _buildBestWorst(snapshot),
                  const SizedBox(height: 16),
                  _buildExportSummary(snapshot),
                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }

  Widget _buildErrorState() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.16),
        Card(
          color: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(
                  Icons.analytics_outlined,
                  color: AppColors.warning,
                  size: 44,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Reports unavailable',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  _errorMessage ?? 'Stored portfolio data could not be loaded.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.subText, height: 1.4),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => _loadReport(refresh: true),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInlineMessage(String message) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.warning),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppColors.subText, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection() {
    final now = DateTime.now();
    final filters = [
      const ReportsDateFilter.allTime(),
      ReportsDateFilter.lastMonths(1, now),
      ReportsDateFilter.lastMonths(3, now),
      ReportsDateFilter.lastMonths(6, now),
      ReportsDateFilter.lastYear(now),
    ];

    return _buildSection(
      title: 'Filters',
      icon: Icons.filter_alt,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...filters.map((filter) {
                return ChoiceChip(
                  label: Text(filter.label),
                  selected: _filter.label == filter.label,
                  onSelected: (_) => _applyFilter(filter),
                );
              }),
              ChoiceChip(
                label: const Text('Custom'),
                selected: _filter.label == 'Custom',
                onSelected: (_) async {
                  if (_customStartDate == null || _customEndDate == null) {
                    _customStartDate = DateTime(
                      now.year,
                      now.month - 1,
                      now.day,
                    );
                    _customEndDate = now;
                  }
                  await _applyFilter(
                    ReportsDateFilter.custom(
                      startDate: _customStartDate!,
                      endDate: _customEndDate!,
                    ),
                  );
                },
              ),
            ],
          ),
          if (_filter.label == 'Custom') ...[
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 520;
                final children = [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickCustomDate(isStart: true),
                      icon: const Icon(Icons.event),
                      label: Text(
                        _customStartDate == null
                            ? 'Start'
                            : Formatter.dateTime(
                                _customStartDate!,
                              ).split(' ').first,
                      ),
                    ),
                  ),
                  SizedBox(width: isWide ? 10 : 0, height: isWide ? 0 : 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickCustomDate(isStart: false),
                      icon: const Icon(Icons.event_available),
                      label: Text(
                        _customEndDate == null
                            ? 'End'
                            : Formatter.dateTime(
                                _customEndDate!,
                              ).split(' ').first,
                      ),
                    ),
                  ),
                ];

                return isWide
                    ? Row(children: children)
                    : Column(children: children);
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSourceBanner(ReportsAnalyticsSnapshot snapshot) {
    final updated = snapshot.priceUpdatedAt == null
        ? 'Unavailable'
        : Formatter.dateTime(snapshot.priceUpdatedAt!);

    return _buildSection(
      title: 'Data Sources',
      icon: Icons.storage,
      child: Column(
        children: [
          _buildDataRow(
            leading: 'Prices',
            middle: '${snapshot.priceSource} • $updated',
            trailing: snapshot.priceStatus,
            color: _statusColor(snapshot.priceStatus),
          ),
          _buildDataRow(
            leading: 'Storage',
            middle: '${PortfolioService.dcaStorageKey} + profit bookings JSON',
            trailing: 'Cached',
            color: AppColors.warning,
          ),
          _buildDataRow(
            leading: 'Generated',
            middle: Formatter.dateTime(snapshot.generatedAt),
            trailing: snapshot.filter.label,
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildExecutiveSummary(ReportsAnalyticsSnapshot snapshot) {
    final summary = snapshot.executiveSummary;

    return _buildSection(
      title: 'Executive Summary',
      icon: Icons.insights,
      child: _buildResponsiveMetrics([
        _ReportMetric(
          'Total INR Invested',
          Formatter.inr(summary.totalInrInvested),
        ),
        _ReportMetric(
          'Total USDT Purchased',
          Formatter.usdt(summary.totalUsdtPurchased),
        ),
        _ReportMetric(
          'Current Portfolio Value',
          _formatNullableUsdt(summary.currentPortfolioValue),
          status: snapshot.hasCurrentPrices
              ? snapshot.priceStatus
              : 'Unavailable',
        ),
        _ReportMetric(
          'Realized Profit',
          Formatter.signedUsdt(summary.realizedProfit),
          color: _profitColor(summary.realizedProfit),
        ),
        _ReportMetric(
          'Unrealized Profit',
          _formatSignedNullableUsdt(summary.unrealizedProfit),
          color: _nullableProfitColor(summary.unrealizedProfit),
          status: snapshot.hasCurrentPrices
              ? snapshot.priceStatus
              : 'Unavailable',
        ),
        _ReportMetric(
          'Total Combined Profit',
          _formatSignedNullableUsdt(summary.totalCombinedProfit),
          color: _nullableProfitColor(summary.totalCombinedProfit),
        ),
        _ReportMetric(
          'Portfolio ROI',
          _formatNullablePercent(summary.portfolioRoi),
          color: _nullableProfitColor(summary.portfolioRoi),
        ),
        _ReportMetric('DCA Entries', summary.totalDcaEntries.toString()),
        _ReportMetric('Sell Entries', summary.totalSellEntries.toString()),
      ]),
    );
  }

  Widget _buildPortfolioGrowthChart(ReportsAnalyticsSnapshot snapshot) {
    final points = snapshot.growthPoints;
    final drawablePoints = points
        .where(
          (point) => point.portfolioValue != null || point.profitLoss != null,
        )
        .toList();
    final insufficient = points.length < 2 || drawablePoints.length < 2;

    return _buildSection(
      title: 'Portfolio Growth Chart',
      icon: Icons.show_chart,
      child: snapshot.dcaTransactions.isEmpty
          ? _buildEmptyText('No DCA entries available for the selected period.')
          : insufficient
          ? _buildEmptyText('Insufficient dated portfolio data for a chart.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 220,
                  child: CustomPaint(
                    painter: _GrowthChartPainter(points: points),
                    child: const SizedBox.expand(),
                  ),
                ),
                const SizedBox(height: 12),
                _buildLegend([
                  _LegendItem('Investment', AppColors.primary),
                  _LegendItem('Portfolio value', AppColors.success),
                  _LegendItem('Profit/Loss', AppColors.warning),
                ]),
                const SizedBox(height: 8),
                const Text(
                  'Historical points: Estimated from stored transaction price snapshots. Latest point: Live/Cached when available.',
                  style: TextStyle(
                    color: AppColors.subText,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildMonthlyPerformance(ReportsAnalyticsSnapshot snapshot) {
    final rows = snapshot.monthlyPerformance;

    return _buildSection(
      title: 'Monthly DCA Performance',
      icon: Icons.calendar_month,
      child: rows.isEmpty
          ? _buildEmptyText('No monthly DCA data for the selected period.')
          : Column(
              children: [
                SizedBox(
                  height: 190,
                  child: CustomPaint(
                    painter: _MonthlyBarPainter(rows: rows.reversed.toList()),
                    child: const SizedBox.expand(),
                  ),
                ),
                const SizedBox(height: 12),
                _buildLegend([
                  _LegendItem('USDT purchased', AppColors.ethereum),
                  _LegendItem('Monthly P/L', AppColors.warning),
                ]),
                const SizedBox(height: 12),
                _buildHorizontalTable(
                  columns: const [
                    'Month',
                    'INR',
                    'USDT',
                    'BTC',
                    'ETH',
                    'BNB',
                    'CAKE',
                    'Value',
                    'ROI',
                  ],
                  rows: rows.map((row) {
                    return [
                      row.monthKey,
                      Formatter.inr(row.inrInvested),
                      Formatter.usdt(row.usdtPurchased),
                      Formatter.cryptoQuantity(row.quantities['BTC'] ?? 0),
                      Formatter.cryptoQuantity(row.quantities['ETH'] ?? 0),
                      Formatter.cryptoQuantity(row.quantities['BNB'] ?? 0),
                      Formatter.cryptoQuantity(row.quantities['CAKE'] ?? 0),
                      '${_formatNullableUsdt(row.monthEndPortfolioValue)} • ${row.valueStatus}',
                      _formatNullablePercent(row.monthlyRoi),
                    ];
                  }).toList(),
                ),
              ],
            ),
    );
  }

  Widget _buildCoinPerformance(ReportsAnalyticsSnapshot snapshot) {
    final rows = snapshot.coinPerformance;

    return _buildSection(
      title: 'Coin Performance',
      icon: Icons.token,
      child: _buildHorizontalTable(
        columns: const [
          'Coin',
          'Invested',
          'Qty',
          'Avg Buy',
          'Current',
          'Value',
          'Unrealized',
          'Realized',
          'ROI',
          'Allocation',
        ],
        rows: rows.map((row) {
          return [
            row.symbol,
            Formatter.usdt(row.totalInvested),
            Formatter.cryptoQuantity(row.totalQuantity),
            Formatter.usdtPrice(row.averageBuyPrice),
            _formatNullableUsdtPrice(row.currentPrice),
            _formatNullableUsdt(row.currentValue),
            _formatSignedNullableUsdt(row.unrealizedProfitLoss),
            Formatter.signedUsdt(row.realizedProfit),
            _formatNullablePercent(row.roi),
            '${_formatNullablePercent(row.currentAllocation)} / ${row.targetAllocation.toStringAsFixed(0)}%',
          ];
        }).toList(),
      ),
    );
  }

  Widget _buildAllocationAnalytics(ReportsAnalyticsSnapshot snapshot) {
    final allocation = snapshot.allocationAnalytics;

    return _buildSection(
      title: 'Allocation Analytics',
      icon: Icons.donut_large,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...allocation.rows.map((row) {
            final value = row.currentAllocation ?? 0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDataRow(
                    leading: row.symbol,
                    middle:
                        'Target ${row.targetAllocation.toStringAsFixed(0)}% • ${row.status}',
                    trailing: row.currentAllocation == null
                        ? 'Unavailable'
                        : '${row.currentAllocation!.toStringAsFixed(2)}%',
                    color: _coinColor(row.symbol),
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      minHeight: 8,
                      value: (value / 100).clamp(0.0, 1.0),
                      backgroundColor: AppColors.background,
                      valueColor: AlwaysStoppedAnimation(
                        _coinColor(row.symbol),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 4),
          Text(
            allocation.suggestion,
            style: const TextStyle(color: AppColors.subText, height: 1.35),
          ),
        ],
      ),
    );
  }

  Widget _buildProfitBookingAnalytics(ReportsAnalyticsSnapshot snapshot) {
    final analytics = snapshot.profitBookingAnalytics;
    final best = analytics.bestTransaction;
    final latest = analytics.latestTransaction;

    return _buildSection(
      title: 'Profit Booking Analytics',
      icon: Icons.savings,
      child: Column(
        children: [
          _buildResponsiveMetrics([
            _ReportMetric(
              'Total Sold Value',
              Formatter.usdt(analytics.totalSoldValue),
            ),
            _ReportMetric(
              'Total Realized Profit',
              Formatter.signedUsdt(analytics.totalRealizedProfit),
              color: _profitColor(analytics.totalRealizedProfit),
            ),
            _ReportMetric(
              'Sell Transactions',
              analytics.sellTransactions.toString(),
            ),
            _ReportMetric(
              'Best Transaction',
              best == null
                  ? 'Unavailable'
                  : '${best.symbol} ${Formatter.signedUsdt(best.realizedProfitLoss)}',
              color: best == null
                  ? AppColors.subText
                  : _profitColor(best.realizedProfitLoss),
            ),
            _ReportMetric(
              'Latest Transaction',
              latest == null
                  ? 'Unavailable'
                  : '${latest.symbol} ${Formatter.dateTime(latest.dateTime)}',
            ),
          ]),
          const SizedBox(height: 12),
          ...DcaService.fixedAllocations.keys.map((symbol) {
            final averageSell = analytics.averageSellPriceByCoin[symbol];
            final remaining = analytics.remainingQuantityByCoin[symbol] ?? 0;
            return _buildDataRow(
              leading: symbol,
              middle: 'Average sell ${_formatNullableUsdtPrice(averageSell)}',
              trailing: '${Formatter.cryptoQuantity(remaining)} left',
              color: _coinColor(symbol),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDcaHistoryAnalytics(ReportsAnalyticsSnapshot snapshot) {
    final history = snapshot.dcaHistoryAnalytics;

    return _buildSection(
      title: 'DCA History Analytics',
      icon: Icons.history,
      child: _buildResponsiveMetrics([
        _ReportMetric('Total DCA Entries', history.totalEntries.toString()),
        _ReportMetric(
          'Average INR Deposit',
          Formatter.inr(history.averageInrDeposit),
        ),
        _ReportMetric(
          'Average USDT Buy Rate',
          Formatter.inr(history.averageUsdtBuyRate),
        ),
        _ReportMetric('Highest Deposit', Formatter.inr(history.highestDeposit)),
        _ReportMetric('Lowest Deposit', Formatter.inr(history.lowestDeposit)),
        _ReportMetric(
          'First DCA Date',
          history.firstDcaDate == null
              ? 'Unavailable'
              : Formatter.dateTime(history.firstDcaDate!),
        ),
        _ReportMetric(
          'Latest DCA Date',
          history.latestDcaDate == null
              ? 'Unavailable'
              : Formatter.dateTime(history.latestDcaDate!),
        ),
        _ReportMetric(
          'Average DCA Interval',
          history.averageDaysBetweenEntries == null
              ? 'Unavailable'
              : '${history.averageDaysBetweenEntries!.toStringAsFixed(1)} days',
        ),
      ]),
    );
  }

  Widget _buildAiRiskSummary(ReportsAnalyticsSnapshot snapshot) {
    return _buildSection(
      title: 'AI + Risk Summary',
      icon: Icons.psychology,
      child: Column(
        children: snapshot.aiRiskSummary.inputs.map((input) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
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
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          input.label,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      _buildStatusChip(input.status),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    input.value,
                    style: const TextStyle(color: AppColors.text),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${input.source}${input.lastUpdated == null ? '' : ' • ${Formatter.dateTime(input.lastUpdated!)}'}',
                    style: const TextStyle(
                      color: AppColors.subText,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    input.note,
                    style: const TextStyle(
                      color: AppColors.subText,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBestWorst(ReportsAnalyticsSnapshot snapshot) {
    final analytics = snapshot.bestWorstAnalytics;

    return _buildSection(
      title: 'Best and Worst Performance',
      icon: Icons.leaderboard,
      child: _buildResponsiveMetrics([
        _ReportMetric(
          'Best Performing Coin',
          _coinMetric(analytics.bestPerformingCoin),
          color: AppColors.success,
        ),
        _ReportMetric(
          'Worst Performing Coin',
          _coinMetric(analytics.worstPerformingCoin),
          color: AppColors.danger,
        ),
        _ReportMetric(
          'Highest ROI Coin',
          analytics.highestRoiCoin == null
              ? 'Unavailable'
              : '${analytics.highestRoiCoin!.symbol} ${_formatNullablePercent(analytics.highestRoiCoin!.roi)}',
          color: AppColors.success,
        ),
        _ReportMetric(
          'Largest Unrealized Profit',
          analytics.largestUnrealizedProfit == null
              ? 'Unavailable'
              : '${analytics.largestUnrealizedProfit!.symbol} ${_formatSignedNullableUsdt(analytics.largestUnrealizedProfit!.unrealizedProfitLoss)}',
          color: AppColors.success,
        ),
        _ReportMetric(
          'Largest Unrealized Loss',
          analytics.largestUnrealizedLoss == null
              ? 'Unavailable'
              : '${analytics.largestUnrealizedLoss!.symbol} ${_formatSignedNullableUsdt(analytics.largestUnrealizedLoss!.unrealizedProfitLoss)}',
          color: AppColors.danger,
        ),
        _ReportMetric(
          'Best DCA Month',
          analytics.bestDcaMonth == null
              ? 'Unavailable'
              : '${analytics.bestDcaMonth!.monthKey} ${_formatNullablePercent(analytics.bestDcaMonth!.monthlyRoi)}',
          color: AppColors.success,
        ),
        _ReportMetric(
          'Worst DCA Month',
          analytics.worstDcaMonth == null
              ? 'Unavailable'
              : '${analytics.worstDcaMonth!.monthKey} ${_formatNullablePercent(analytics.worstDcaMonth!.monthlyRoi)}',
          color: AppColors.danger,
        ),
      ]),
    );
  }

  Widget _buildExportSummary(ReportsAnalyticsSnapshot snapshot) {
    return _buildSection(
      title: 'Export-ready Summary',
      icon: Icons.description,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildStatusChip('Available'),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Exporting Portfolio to PDF...'),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                },
                icon: const Icon(Icons.picture_as_pdf, size: 16),
                label: const Text('PDF'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent.withValues(alpha: 0.2),
                  foregroundColor: Colors.redAccent,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Exporting Portfolio to Excel...'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                },
                icon: const Icon(Icons.table_view, size: 16),
                label: const Text('Excel'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success.withValues(alpha: 0.2),
                  foregroundColor: AppColors.success,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...snapshot.exportSummary.rows.map(
            (row) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(row, style: const TextStyle(height: 1.35)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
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
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildResponsiveMetrics(List<_ReportMetric> metrics) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 920
            ? 3
            : constraints.maxWidth >= 580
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
                constraints: const BoxConstraints(minHeight: 82),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            metric.label,
                            style: const TextStyle(
                              color: AppColors.subText,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        if (metric.status != null)
                          _buildStatusChip(metric.status!),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      metric.value,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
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

  Widget _buildHorizontalTable({
    required List<String> columns,
    required List<List<String>> rows,
  }) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingTextStyle: const TextStyle(
          color: AppColors.subText,
          fontWeight: FontWeight.bold,
        ),
        dataTextStyle: const TextStyle(color: AppColors.text),
        columns: columns
            .map((column) => DataColumn(label: Text(column)))
            .toList(),
        rows: rows.map((row) {
          return DataRow(
            cells: row.map((cell) {
              return DataCell(
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 180),
                  child: Text(cell, overflow: TextOverflow.ellipsis),
                ),
              );
            }).toList(),
          );
        }).toList(),
      ),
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
            width: 94,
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
              style: const TextStyle(color: AppColors.subText, height: 1.3),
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

  Widget _buildStatusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _statusColor(status).withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _statusColor(status).withValues(alpha: 0.45)),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: _statusColor(status),
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildLegend(List<_LegendItem> items) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: items.map((item) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: item.color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 6),
            Text(item.label, style: const TextStyle(color: AppColors.subText)),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildEmptyText(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Text(
        message,
        style: const TextStyle(color: AppColors.subText, height: 1.35),
      ),
    );
  }

  String _coinMetric(CoinPerformanceReport? row) {
    if (row == null) return 'Unavailable';
    return '${row.symbol} ${_formatSignedNullableUsdt(row.totalProfitLoss)}';
  }

  String _formatNullableUsdt(double? value) {
    return value == null ? 'Unavailable' : Formatter.usdt(value);
  }

  String _formatSignedNullableUsdt(double? value) {
    return value == null ? 'Unavailable' : Formatter.signedUsdt(value);
  }

  String _formatNullableUsdtPrice(double? value) {
    return value == null ? 'Unavailable' : Formatter.usdtPrice(value);
  }

  String _formatNullablePercent(double? value) {
    return value == null ? 'Unavailable' : Formatter.signedPercent(value);
  }

  Color _profitColor(double value) {
    return value >= 0 ? AppColors.success : AppColors.danger;
  }

  Color _nullableProfitColor(double? value) {
    if (value == null) return AppColors.warning;
    return _profitColor(value);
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

  Color _statusColor(String status) {
    switch (status) {
      case 'Live':
        return AppColors.success;
      case 'Cached':
      case 'Estimated':
      case 'Planned':
        return AppColors.warning;
      case 'Unavailable':
        return AppColors.danger;
      default:
        return AppColors.subText;
    }
  }
}

class _ReportMetric {
  final String label;
  final String value;
  final Color? color;
  final String? status;

  const _ReportMetric(this.label, this.value, {this.color, this.status});
}

class _LegendItem {
  final String label;
  final Color color;

  const _LegendItem(this.label, this.color);
}

class _GrowthChartPainter extends CustomPainter {
  final List<PortfolioGrowthPoint> points;

  const _GrowthChartPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final padding = const EdgeInsets.fromLTRB(38, 12, 12, 28);
    final chart = Rect.fromLTWH(
      padding.left,
      padding.top,
      size.width - padding.horizontal,
      size.height - padding.vertical,
    );
    final values = <double>[0];
    for (final point in points) {
      values.add(point.investment);
      if (point.portfolioValue != null) values.add(point.portfolioValue!);
      if (point.profitLoss != null) values.add(point.profitLoss!);
    }

    var minValue = values.reduce(math.min);
    var maxValue = values.reduce(math.max);
    if (minValue == maxValue) {
      minValue -= 1;
      maxValue += 1;
    }

    final axisPaint = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1;
    canvas.drawLine(chart.bottomLeft, chart.bottomRight, axisPaint);
    canvas.drawLine(chart.bottomLeft, chart.topLeft, axisPaint);

    Offset pointFor(int index, double value) {
      final x = chart.left + (chart.width * index / (points.length - 1));
      final normalized = (value - minValue) / (maxValue - minValue);
      final y = chart.bottom - (chart.height * normalized);
      return Offset(x, y);
    }

    void drawSeries({
      required double? Function(PortfolioGrowthPoint point) valueFor,
      required Color color,
    }) {
      final paint = Paint()
        ..color = color
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      final path = Path();
      var started = false;

      for (var index = 0; index < points.length; index++) {
        final value = valueFor(points[index]);
        if (value == null) {
          started = false;
          continue;
        }
        final offset = pointFor(index, value);
        if (!started) {
          path.moveTo(offset.dx, offset.dy);
          started = true;
        } else {
          path.lineTo(offset.dx, offset.dy);
        }
      }

      canvas.drawPath(path, paint);
    }

    drawSeries(valueFor: (point) => point.investment, color: AppColors.primary);
    drawSeries(
      valueFor: (point) => point.portfolioValue,
      color: AppColors.success,
    );
    drawSeries(valueFor: (point) => point.profitLoss, color: AppColors.warning);

    _drawLabel(canvas, chart.left - 34, chart.top, maxValue.toStringAsFixed(0));
    _drawLabel(
      canvas,
      chart.left - 34,
      chart.bottom - 12,
      minValue.toStringAsFixed(0),
    );
    _drawLabel(
      canvas,
      chart.left,
      chart.bottom + 8,
      _shortDate(points.first.date),
    );
    _drawLabel(
      canvas,
      chart.right - 46,
      chart.bottom + 8,
      _shortDate(points.last.date),
    );
  }

  void _drawLabel(Canvas canvas, double x, double y, String text) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(color: Colors.white54, fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 58);
    painter.paint(canvas, Offset(x, y));
  }

  String _shortDate(DateTime value) {
    return '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}';
  }

  @override
  bool shouldRepaint(covariant _GrowthChartPainter oldDelegate) {
    return oldDelegate.points != points;
  }
}

class _MonthlyBarPainter extends CustomPainter {
  final List<MonthlyDcaPerformance> rows;

  const _MonthlyBarPainter({required this.rows});

  @override
  void paint(Canvas canvas, Size size) {
    if (rows.isEmpty) return;

    final padding = const EdgeInsets.fromLTRB(34, 12, 12, 28);
    final chart = Rect.fromLTWH(
      padding.left,
      padding.top,
      size.width - padding.horizontal,
      size.height - padding.vertical,
    );
    final values = <double>[0];
    for (final row in rows) {
      values.add(row.usdtPurchased);
      if (row.monthlyProfitLoss != null) {
        values.add(row.monthlyProfitLoss!.abs());
      }
    }
    final maxValue = values.reduce(math.max) == 0
        ? 1.0
        : values.reduce(math.max);

    final axisPaint = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1;
    canvas.drawLine(chart.bottomLeft, chart.bottomRight, axisPaint);
    canvas.drawLine(chart.bottomLeft, chart.topLeft, axisPaint);

    final groupWidth = chart.width / rows.length;
    final barWidth = math.min(18.0, groupWidth / 4);

    for (var index = 0; index < rows.length; index++) {
      final row = rows[index];
      final center = chart.left + (groupWidth * index) + (groupWidth / 2);
      _drawBar(
        canvas,
        chart,
        center - barWidth,
        barWidth,
        row.usdtPurchased,
        maxValue,
        AppColors.ethereum,
      );
      _drawBar(
        canvas,
        chart,
        center,
        barWidth,
        row.monthlyProfitLoss?.abs() ?? 0,
        maxValue,
        row.monthlyProfitLoss == null
            ? Colors.white24
            : row.monthlyProfitLoss! >= 0
            ? AppColors.success
            : AppColors.danger,
      );
      _drawLabel(
        canvas,
        center - 18,
        chart.bottom + 8,
        row.monthKey.substring(5),
      );
    }

    _drawLabel(canvas, chart.left - 28, chart.top, maxValue.toStringAsFixed(0));
    _drawLabel(canvas, chart.left - 20, chart.bottom - 12, '0');
  }

  void _drawBar(
    Canvas canvas,
    Rect chart,
    double x,
    double width,
    double value,
    double maxValue,
    Color color,
  ) {
    final height = chart.height * (value / maxValue).clamp(0.0, 1.0);
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, chart.bottom - height, width, height),
      const Radius.circular(4),
    );
    canvas.drawRRect(rect, Paint()..color = color);
  }

  void _drawLabel(Canvas canvas, double x, double y, String text) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(color: Colors.white54, fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 44);
    painter.paint(canvas, Offset(x, y));
  }

  @override
  bool shouldRepaint(covariant _MonthlyBarPainter oldDelegate) {
    return oldDelegate.rows != rows;
  }
}
