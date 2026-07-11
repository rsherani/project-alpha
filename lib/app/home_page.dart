import 'package:flutter/material.dart';

import '../services/market_service.dart';
import '../widgets/ai_score_card.dart';
import '../widgets/alpha_card.dart';
import '../widgets/best_opportunity_card.dart';
import '../widgets/bitcoin_cycle_card.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/fear_greed_card.dart';
import '../widgets/risk_radar_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1020),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'PROJECT ALPHA',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const DashboardHeader(),
          const SizedBox(height: 18),

          const AiScoreCard(),
          const SizedBox(height: 16),

          AlphaCard(
            title: 'Overall Market Mood',
            value: MarketService.marketMood,
            valueColor: Colors.greenAccent,
            icon: Icons.trending_up,
          ),
          const SizedBox(height: 16),

          AlphaCard(
            title: 'AI Conclusion',
            value: MarketService.aiConclusion,
            valueColor: Colors.greenAccent,
            icon: Icons.psychology,
          ),
          const SizedBox(height: 16),

          AlphaCard(
            title: 'Smart Money',
            value: MarketService.smartMoney,
            valueColor: Colors.blueAccent,
            icon: Icons.account_balance,
          ),
          const SizedBox(height: 16),

          const FearGreedCard(),
          const SizedBox(height: 16),

          const BitcoinCycleCard(),
          const SizedBox(height: 16),

          const RiskRadarCard(),
          const SizedBox(height: 16),

          const BestOpportunityCard(),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}