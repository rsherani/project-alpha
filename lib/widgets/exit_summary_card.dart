import 'package:flutter/material.dart';
import '../models/portfolio_model.dart';
import '../utils/app_colors.dart';

class ExitSummaryCard extends StatelessWidget {
  final ExitStrategySnapshot snapshot;

  const ExitSummaryCard({super.key, required this.snapshot});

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
                Icon(Icons.exit_to_app, color: Colors.redAccent),
                SizedBox(width: 8),
                Text(
                  'Exit Strategy',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'System Action: ${snapshot.signalDecision.signal}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: snapshot.signalDecision.signal == 'HOLD'
                    ? Colors.orangeAccent
                    : Colors.redAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
