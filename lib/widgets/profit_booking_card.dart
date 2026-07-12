import 'package:flutter/material.dart';
import '../models/ai_score_model.dart';

class ProfitBookingCard extends StatelessWidget {
  final AiDecisionResult? result;
  const ProfitBookingCard({super.key, this.result});

  @override
  Widget build(BuildContext context) {
    final score = result?.score ?? 50;
    String rec = "Hold Position";
    if (score < 40) rec = "Consider Taking Profits (25-50%)";
    if (score < 30) rec = "Reduce Risk Heavily (50%+)";
    if (score > 70) rec = "Do Not Sell - Trend is Strong";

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
                Icon(Icons.savings, color: Colors.lightGreen),
                SizedBox(width: 10),
                Text(
                  "PROFIT BOOKING",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              rec,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.amberAccent,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "AI generated sell-side recommendation.",
              style: TextStyle(color: Colors.white54),
            ),
          ],
        ),
      ),
    );
  }
}
