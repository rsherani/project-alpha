import 'package:flutter/material.dart';
import '../models/ai_score_model.dart';
import '../utils/app_colors.dart';

class DataSourceHealthCard extends StatelessWidget {
  final AiDecisionResult? result;

  const DataSourceHealthCard({super.key, required this.result});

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
                Icon(Icons.health_and_safety, color: Colors.greenAccent),
                SizedBox(width: 8),
                Text(
                  'Data Source Health',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (result == null)
              const Text('Unavailable', style: TextStyle(color: Colors.white54))
            else
              ...result!.sources.map(
                (s) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s.metric,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                      Text(
                        s.isLive
                            ? 'LIVE'
                            : (s.isEstimated ? 'CACHED/EST' : 'UNAVAILABLE'),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: s.isLive
                              ? Colors.greenAccent
                              : (s.isEstimated
                                    ? Colors.orangeAccent
                                    : Colors.redAccent),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
