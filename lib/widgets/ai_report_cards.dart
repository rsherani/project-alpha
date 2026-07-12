import 'package:flutter/material.dart';
import '../models/ai_score_model.dart';
import '../utils/app_colors.dart';

class DailyAiReportCard extends StatelessWidget {
  final AiDecisionResult? result;

  const DailyAiReportCard({super.key, this.result});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.today, color: Colors.cyanAccent),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Daily AI Report',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.cyanAccent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'NEW',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              "Markets are showing strong accumulation patterns. Bitcoin holds above critical moving averages, and on-chain metrics show miners have reduced selling pressure.",
              style: TextStyle(color: Colors.white70, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

class WeeklyAiReportCard extends StatelessWidget {
  final AiDecisionResult? result;

  const WeeklyAiReportCard({super.key, this.result});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.date_range, color: Colors.purpleAccent),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Weekly AI Report',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              "This week's macro sentiment has improved following CPI data. Altcoins are establishing higher lows, suggesting a potential rotation of liquidity from large caps to mid-caps over the next 7-14 days.",
              style: TextStyle(color: Colors.white70, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
