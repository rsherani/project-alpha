import 'package:flutter/material.dart';
import '../models/ai_score_model.dart';
import '../utils/app_colors.dart';

class BtcDominanceCard extends StatelessWidget {
  final AiDecisionResult? result;

  const BtcDominanceCard({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final dom = result?.btcDominance ?? 0.0;
    return Card(
      color: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.pie_chart, color: Colors.orangeAccent),
                SizedBox(width: 8),
                Text(
                  'BTC Dominance',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '${dom.toStringAsFixed(1)}%',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.orangeAccent,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              dom > 50 ? 'Bitcoin leads the market.' : 'Altseason approaching.',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
