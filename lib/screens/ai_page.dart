import 'package:flutter/material.dart';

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

class AiPage extends StatelessWidget {
  const AiPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1020),
      appBar: AppBar(
        title: const Text("AI Assistant"),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          AiScoreCard(),
          SizedBox(height: 16),
          AlphaBrainCard(),
          SizedBox(height: 16),
          WorldDirectionCard(),
          SizedBox(height: 16),
          MarketMoodCard(),
          SizedBox(height: 16),
          SmartMoneyCard(),
          SizedBox(height: 16),
          FearGreedCard(),
          SizedBox(height: 16),
          BitcoinCycleCard(),
          SizedBox(height: 16),
          ReserveRiskCard(),
          SizedBox(height: 16),
          MvrvCard(),
          SizedBox(height: 16),
          RiskRadarCard(),
          SizedBox(height: 16),
          BestOpportunityCard(),
          SizedBox(height: 30),
        ],
      ),
    );
  }
}
