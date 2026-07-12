import 'package:flutter/material.dart';
import '../models/ai_score_model.dart';

class FearGreedCard extends StatelessWidget {
  final AiDecisionResult? result;
  const FearGreedCard({super.key, this.result});

  @override
  Widget build(BuildContext context) {
    final int score = result?.fearGreed ?? 50;
    final bool unavailable = result?.fearGreed == null;

    String status = result?.fearGreedClassification ?? "Neutral";
    Color color = Colors.amber;

    if (unavailable) {
      status = "Data Unavailable";
      color = Colors.orangeAccent;
    } else if (score >= 75) {
      color = Colors.redAccent;
    } else if (score >= 60) {
      color = Colors.orange;
    } else if (score >= 45) {
      color = Colors.amber;
    } else if (score >= 25) {
      color = Colors.lightGreen;
    } else {
      color = Colors.green;
    }

    return Card(
      color: const Color(0xFF1A2238),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.sentiment_satisfied_alt,
                  color: Colors.amber,
                  size: 30,
                ),
                SizedBox(width: 10),
                Text(
                  "Fear & Greed Index",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                unavailable ? "Unavailable" : score.toString(),
                style: TextStyle(
                  fontSize: unavailable ? 30 : 46,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                status,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: 18),
            LinearProgressIndicator(
              value: score / 100,
              minHeight: 12,
              borderRadius: BorderRadius.circular(12),
              color: color,
              backgroundColor: Colors.white12,
            ),
            const SizedBox(height: 14),
            const Text(
              "Live • Alternative.me",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
