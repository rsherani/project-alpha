import 'package:flutter/material.dart';
import '../services/ai_score_service.dart';

class AiScoreCard extends StatelessWidget {
  const AiScoreCard({super.key});

  Color getScoreColor(int score) {
    if (score >= 80) return Colors.greenAccent;
    if (score >= 65) return Colors.lightGreen;
    if (score >= 50) return Colors.orangeAccent;
    if (score >= 35) return Colors.deepOrange;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    final int score = AiScoreService.totalScore;
    final Color scoreColor = getScoreColor(score);

    return Card(
      color: const Color(0xFF1A2238),
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            const Text(
              "AI SCORE",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              "$score / 100",
              style: TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.bold,
                color: scoreColor,
              ),
            ),

            const SizedBox(height: 12),

            LinearProgressIndicator(
              value: score / 100,
              minHeight: 12,
              borderRadius: BorderRadius.circular(12),
              color: scoreColor,
              backgroundColor: Colors.white12,
            ),

            const SizedBox(height: 20),

            Text(
              AiScoreService.signal,
              style: TextStyle(
                fontSize: 22,
                color: scoreColor,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              AiScoreService.marketCondition,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}