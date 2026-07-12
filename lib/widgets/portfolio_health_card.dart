import 'package:flutter/material.dart';
import '../models/ai_score_model.dart';

class PortfolioHealthCard extends StatelessWidget {
  final AiDecisionResult? result;
  const PortfolioHealthCard({super.key, this.result});

  @override
  Widget build(BuildContext context) {
    final healthScore = result?.score != null
        ? ((result!.score + 100) / 2).clamp(0, 100)
        : 75;

    Color color = Colors.green;
    if (healthScore < 50) color = Colors.orange;
    if (healthScore < 30) color = Colors.red;

    return Card(
      color: const Color(0xFF1A2238),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.health_and_safety, color: Colors.greenAccent),
                SizedBox(width: 10),
                Text(
                  "PORTFOLIO HEALTH",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              "${healthScore.toInt()}/100",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "Overall synthetic health score.",
              style: TextStyle(color: Colors.white54),
            ),
          ],
        ),
      ),
    );
  }
}
