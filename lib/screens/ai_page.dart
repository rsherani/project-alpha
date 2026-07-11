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
import '../widgets/mvrv_card.dart';
import '../widgets/reserve_risk_card.dart';
import '../widgets/smart_money_card.dart';
import '../widgets/world_direction_card.dart';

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
            return const Center(child: CircularProgressIndicator());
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
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (result.isCached) ...[
            _buildCachedBanner(result),
            const SizedBox(height: 16),
          ],
          AiScoreCard(result: result),
          const SizedBox(height: 16),
          AlphaBrainCard(result: result),
          const SizedBox(height: 16),
          const WorldDirectionCard(),
          const SizedBox(height: 16),
          const MarketMoodCard(),
          const SizedBox(height: 16),
          const SmartMoneyCard(),
          const SizedBox(height: 16),
          const FearGreedCard(),
          const SizedBox(height: 16),
          const BitcoinCycleCard(),
          const SizedBox(height: 16),
          const ReserveRiskCard(),
          const SizedBox(height: 16),
          const MvrvCard(),
          const SizedBox(height: 16),
          const RiskRadarCard(),
          const SizedBox(height: 16),
          BestOpportunityCard(result: result),
          const SizedBox(height: 30),
        ],
      ),
    );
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
