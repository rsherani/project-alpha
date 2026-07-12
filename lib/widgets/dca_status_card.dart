import 'package:flutter/material.dart';
import '../models/portfolio_model.dart';
import '../utils/app_colors.dart';
import '../utils/formatter.dart';

class DcaStatusCard extends StatelessWidget {
  final ExitStrategySnapshot snapshot;

  const DcaStatusCard({super.key, required this.snapshot});

  @override
  Widget build(BuildContext context) {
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
                Icon(Icons.timeline, color: Colors.greenAccent),
                SizedBox(width: 8),
                Text(
                  'DCA Status',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Total Inv: ${Formatter.inr(snapshot.summary.totalInvestment)}',
              style: const TextStyle(fontSize: 14, color: Colors.white70),
            ),
            const SizedBox(height: 8),
            Text(
              'USDT Bought: \${Formatter.usdt((snapshot.summary.totalInvestment / 83.0))}',
              style: const TextStyle(fontSize: 14, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
