import 'package:flutter/material.dart';
import '../services/ai_score_service.dart';

class FearGreedCard extends StatelessWidget {
  const FearGreedCard({super.key});

  @override
  Widget build(BuildContext context) {
    final double score = AiScoreService.fearGreedScore;
    final bool unavailable = AiScoreService.fearGreedStatus == "Unavailable";

    String status;
    Color color;

    if (unavailable) {
      status = "Data Unavailable";
      color = Colors.orangeAccent;
    } else if (score >= 75) {
      status = "Extreme Greed";
      color = Colors.redAccent;
    } else if (score >= 60) {
      status = "Greed";
      color = Colors.orange;
    } else if (score >= 45) {
      status = "Neutral";
      color = Colors.amber;
    } else if (score >= 25) {
      status = "Fear";
      color = Colors.lightGreen;
    } else {
      status = "Extreme Fear";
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
                unavailable ? "Unavailable" : score.toInt().toString(),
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

            Text(
              "${AiScoreService.fearGreedStatus} • "
              "${AiScoreService.fearGreedSource}"
              "${AiScoreService.fearGreedLastUpdated == null ? '' : ' • ${_formatDate(AiScoreService.fearGreedLastUpdated!)}'}",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime value) {
    final local = value.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return "${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} $hour:$minute";
  }
}
