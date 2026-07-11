import 'package:flutter/material.dart';
import '../models/ai_score_model.dart';
import '../services/ai_score_service.dart';

class BestOpportunityCard extends StatelessWidget {
  final AiDecisionResult? result;

  const BestOpportunityCard({super.key, this.result});

  @override
  Widget build(BuildContext context) {
    final int score = result?.score ?? AiScoreService.totalScore;

    String coin;
    String action;
    Color color;
    IconData icon;

    if (result != null) {
      coin = result!.bestOpportunity;
      action = result!.signal;
      color = result!.signal == "BUY"
          ? Colors.greenAccent
          : result!.signal == "HOLD"
          ? Colors.lightGreen
          : result!.signal == "WAIT"
          ? Colors.orangeAccent
          : Colors.redAccent;
      icon = result!.signal == "BUY"
          ? Icons.trending_up
          : result!.signal == "HOLD"
          ? Icons.pause_circle
          : result!.signal == "WAIT"
          ? Icons.hourglass_bottom
          : Icons.warning_amber_rounded;
    } else if (score >= 80) {
      coin = "BTC";
      action = "STRONG BUY";
      color = Colors.greenAccent;
      icon = Icons.rocket_launch;
    } else if (score >= 65) {
      coin = "ETH";
      action = "BUY";
      color = Colors.lightGreen;
      icon = Icons.trending_up;
    } else if (score >= 50) {
      coin = "BNB";
      action = "HOLD";
      color = Colors.orangeAccent;
      icon = Icons.pause_circle;
    } else {
      coin = "USDT";
      action = "WAIT";
      color = Colors.redAccent;
      icon = Icons.warning_amber_rounded;
    }

    return Card(
      color: const Color(0xFF1A2238),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 32),
                const SizedBox(width: 10),
                const Text(
                  "Best Opportunity",
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                ),
              ],
            ),

            const SizedBox(height: 24),

            Text(
              coin,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: result == null ? 40 : 30,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              action,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),

            const SizedBox(height: 18),

            Text(
              result?.conclusionHi ??
                  "AI Recommendation based on overall market score.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}
