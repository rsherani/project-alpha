import 'package:flutter/material.dart';

import '../models/ai_score_model.dart';
import '../models/coin_model.dart';
import '../models/portfolio_model.dart';
import '../services/crypto_service.dart';
import '../services/decision_engine_service.dart';
import '../services/portfolio_service.dart';
import '../services/profit_booking_service.dart';
import '../services/market_service.dart';

import '../widgets/dashboard_header.dart';
import '../widgets/portfolio_card.dart';
import '../widgets/live_market_card.dart';
import '../widgets/ai_score_card.dart';
import '../widgets/fear_greed_card.dart';
import '../widgets/bitcoin_cycle_card.dart';
import '../widgets/risk_radar_card.dart';
import '../widgets/best_opportunity_card.dart';
import '../widgets/market_mood_card.dart';
import '../widgets/smart_money_card.dart';
import '../widgets/btc_dominance_card.dart';
import '../widgets/news_summary_card.dart';
import '../widgets/dca_status_card.dart';
import '../widgets/exit_summary_card.dart';
import '../widgets/alerts_preview_card.dart';
import '../widgets/quick_actions_card.dart';
import '../widgets/data_source_health_card.dart';

import '../utils/formatter.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isLoading = true;
  AiDecisionResult? _aiDecision;
  List<CoinModel> _coins = [];
  ExitStrategySnapshot _exitSnapshot = ExitStrategySnapshot.empty;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _aiDecision = await DecisionEngineService.loadLiveDecision();
      _coins = await CryptoService.getMarketData();

      if (_coins.isNotEmpty) {
        final btc = _coin('BTC');
        final eth = _coin('ETH');
        final bnb = _coin('BNB');
        final cake = _coin('CAKE');

        if (btc != null && eth != null && bnb != null && cake != null) {
          MarketService.updatePrices(
            btc: btc.currentPrice,
            eth: eth.currentPrice,
            bnb: bnb.currentPrice,
            cake: cake.currentPrice,
            btcChange: btc.priceChange24h,
            ethChange: eth.priceChange24h,
            bnbChange: bnb.priceChange24h,
            cakeChange: cake.priceChange24h,
            updatedAt: DateTime.now(),
          );
        }
      }

      final pricesMap = {
        for (final coin in _coins) coin.symbol.toUpperCase(): coin.currentPrice,
      };
      final portfolioSnapshot = await PortfolioService.loadDcaSnapshot(
        currentPrices: pricesMap,
      );
      final profitBookings =
          await ProfitBookingService.loadProfitBookingTransactions();
      final settings = await ProfitBookingService.loadSettings();

      _exitSnapshot = ProfitBookingService.buildExitSnapshot(
        portfolioSnapshot: portfolioSnapshot,
        profitBookings: profitBookings,
        settings: settings,
        aiDecision: _aiDecision,
      );
    } catch (e) {
      debugPrint("Error loading dashboard data: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  CoinModel? _coin(String symbol) {
    try {
      return _coins.firstWhere((c) => c.symbol.toUpperCase() == symbol);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: RefreshIndicator(
        onRefresh: _loadDashboardData,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverAppBar(
              backgroundColor: Theme.of(
                context,
              ).scaffoldBackgroundColor.withValues(alpha: 0.9),
              elevation: 0,
              pinned: true,
              centerTitle: true,
              title: const Text(
                'PROJECT ALPHA',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2.0,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  if (_isLoading && _coins.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else ...[
                    const DashboardHeader(),
                    const SizedBox(height: 16),

                    // Quick Actions
                    const QuickActionsCard(),
                    const SizedBox(height: 16),

                    // Portfolio Quick Summary
                    Row(
                      children: [
                        Expanded(
                          child: PortfolioCard(
                            title: 'Portfolio Value',
                            value: Formatter.usdt(
                              _exitSnapshot.summary.remainingPortfolioValue,
                            ),
                            icon: Icons.account_balance_wallet,
                            color: Colors.blueAccent,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: PortfolioCard(
                            title: 'ROI (%)',
                            value: Formatter.signedPercent(
                              _exitSnapshot.summary.portfolioRoiPercentage,
                            ),
                            icon: Icons.show_chart,
                            color:
                                _exitSnapshot.summary.portfolioRoiPercentage >=
                                    0
                                ? Colors.greenAccent
                                : Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    LayoutBuilder(
                      builder: (context, constraints) {
                        final double width = constraints.maxWidth;
                        final bool isWide = width > 600;
                        final double cardWidth = isWide
                            ? (width / 2) - 8
                            : width;

                        return Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            SizedBox(
                              width: cardWidth,
                              child: DcaStatusCard(snapshot: _exitSnapshot),
                            ),
                            SizedBox(
                              width: cardWidth,
                              child: ExitSummaryCard(snapshot: _exitSnapshot),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    // Live Market Snapshot
                    LiveMarketCard(coins: _coins, loading: _isLoading),
                    const SizedBox(height: 16),

                    // AI Conclusion
                    AiScoreCard(result: _aiDecision),
                    const SizedBox(height: 16),

                    LayoutBuilder(
                      builder: (context, constraints) {
                        final double width = constraints.maxWidth;
                        final bool isWide = width > 600;
                        final double cardWidth = isWide
                            ? (width / 2) - 8
                            : width;

                        return Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            SizedBox(
                              width: cardWidth,
                              child: MarketMoodCard(result: _aiDecision),
                            ),
                            SizedBox(
                              width: cardWidth,
                              child: SmartMoneyCard(result: _aiDecision),
                            ),
                            SizedBox(
                              width: cardWidth,
                              child: BitcoinCycleCard(result: _aiDecision),
                            ),
                            SizedBox(
                              width: cardWidth,
                              child: RiskRadarCard(result: _aiDecision),
                            ),
                            SizedBox(
                              width: cardWidth,
                              child: FearGreedCard(result: _aiDecision),
                            ),
                            SizedBox(
                              width: cardWidth,
                              child: BtcDominanceCard(result: _aiDecision),
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 16),
                    BestOpportunityCard(result: _aiDecision),
                    const SizedBox(height: 16),

                    // News Summary & Alerts
                    const NewsSummaryCard(),
                    const SizedBox(height: 16),
                    const AlertsPreviewCard(),
                    const SizedBox(height: 16),

                    // Data Source Health
                    DataSourceHealthCard(result: _aiDecision),
                    const SizedBox(height: 40),
                  ],
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
