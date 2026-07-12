import 'package:flutter/material.dart';

import '../models/ai_score_model.dart';
import '../services/decision_engine_service.dart';
import '../widgets/ai_score_card.dart';
import '../widgets/alpha_brain_card.dart';
import '../widgets/fear_greed_card.dart';
import '../widgets/bitcoin_cycle_card.dart';
import '../widgets/risk_radar_card.dart';
import '../widgets/best_opportunity_card.dart';
import '../widgets/market_mood_card.dart';
import '../widgets/smart_money_card.dart';
import '../widgets/worst_performing_card.dart';
import '../widgets/dca_recommendation_card.dart';
import '../widgets/profit_booking_card.dart';
import '../widgets/portfolio_health_card.dart';
import '../widgets/market_summary_card.dart';
import '../widgets/ai_report_cards.dart';

class AiPage extends StatefulWidget {
  const AiPage({super.key});

  @override
  State<AiPage> createState() => _AiPageState();
}

class _AiPageState extends State<AiPage> {
  late Future<AiDecisionResult> decisionFuture;

  @override
  void initState() {
    super.initState();
    decisionFuture = DecisionEngineService.loadLiveDecision();
  }

  void retry() {
    setState(() {
      decisionFuture = DecisionEngineService.loadLiveDecision();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1020),
      appBar: AppBar(title: const Text("AI Assistant"), centerTitle: true),
      body: FutureBuilder<AiDecisionResult>(
        future: decisionFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.cyanAccent),
            );
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return _buildErrorState();
          }

          return _buildDecisionList(snapshot.data!);
        },
      ),
    );
  }

  Widget _buildDecisionList(AiDecisionResult result) {
    return RefreshIndicator(
      onRefresh: () async {
        final nextResult = await DecisionEngineService.loadLiveDecision();
        if (!mounted) return;
        setState(() {
          decisionFuture = Future.value(nextResult);
        });
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 800;
          final isTablet = constraints.maxWidth > 600 && !isWide;

          int crossAxisCount = 1;
          if (isWide) crossAxisCount = 3;
          if (isTablet) crossAxisCount = 2;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (result.isCached) ...[
                _buildCachedBanner(result),
                const SizedBox(height: 16),
              ],

              MarketSummaryCard(result: result),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _gridItem(
                    DailyAiReportCard(result: result),
                    crossAxisCount,
                    constraints.maxWidth - 32,
                  ),
                  _gridItem(
                    WeeklyAiReportCard(result: result),
                    crossAxisCount,
                    constraints.maxWidth - 32,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Top row
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _gridItem(
                    AiScoreCard(result: result),
                    crossAxisCount,
                    constraints.maxWidth - 32,
                  ),
                  _gridItem(
                    AlphaBrainCard(result: result),
                    crossAxisCount,
                    constraints.maxWidth - 32,
                  ),
                  _gridItem(
                    PortfolioHealthCard(result: result),
                    crossAxisCount,
                    constraints.maxWidth - 32,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Middle row
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _gridItem(
                    MarketMoodCard(result: result),
                    crossAxisCount,
                    constraints.maxWidth - 32,
                  ),
                  _gridItem(
                    SmartMoneyCard(result: result),
                    crossAxisCount,
                    constraints.maxWidth - 32,
                  ),
                  _gridItem(
                    FearGreedCard(result: result),
                    crossAxisCount,
                    constraints.maxWidth - 32,
                  ),
                  _gridItem(
                    BitcoinCycleCard(result: result),
                    crossAxisCount,
                    constraints.maxWidth - 32,
                  ),
                  _gridItem(
                    RiskRadarCard(result: result),
                    crossAxisCount,
                    constraints.maxWidth - 32,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Recommendations row
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _gridItem(
                    BestOpportunityCard(result: result),
                    crossAxisCount,
                    constraints.maxWidth - 32,
                  ),
                  _gridItem(
                    WorstPerformingCard(result: result),
                    crossAxisCount,
                    constraints.maxWidth - 32,
                  ),
                  _gridItem(
                    DcaRecommendationCard(result: result),
                    crossAxisCount,
                    constraints.maxWidth - 32,
                  ),
                  _gridItem(
                    ProfitBookingCard(result: result),
                    crossAxisCount,
                    constraints.maxWidth - 32,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Removed fake data cards as per project vision
              const SizedBox(height: 30),
            ],
          );
        },
      ),
    );
  }

  Widget _gridItem(Widget child, int count, double totalWidth) {
    if (count == 1) return SizedBox(width: totalWidth, child: child);

    // Calculate width with spacing
    double spacing = 16.0;
    double width = (totalWidth - (spacing * (count - 1))) / count;
    return SizedBox(width: width, child: child);
  }

  Widget _buildCachedBanner(AiDecisionResult result) {
    return Card(
      color: const Color(0xFF1A2238),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.cloud_off, color: Colors.orangeAccent),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                result.statusMessage,
                style: const TextStyle(color: Colors.white70, height: 1.35),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.18),
        Card(
          color: const Color(0xFF1A2238),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(
                  Icons.wifi_off,
                  color: Colors.orangeAccent,
                  size: 44,
                ),
                const SizedBox(height: 16),
                const Text(
                  "AI data unavailable",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Live market data could not be loaded. Check your connection and try again.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, height: 1.4),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: retry,
                  icon: const Icon(Icons.refresh),
                  label: const Text("Retry"),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
