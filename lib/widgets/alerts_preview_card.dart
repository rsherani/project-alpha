import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class AlertsPreviewCard extends StatelessWidget {
  const AlertsPreviewCard({super.key});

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
                Icon(Icons.notifications_active, color: Colors.amberAccent),
                SizedBox(width: 8),
                Text(
                  'Alerts Preview',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildAlert('BTC crossed \\\$60,000', '1h ago', Colors.greenAccent),
            const SizedBox(height: 8),
            _buildAlert(
              'High Volatility Warning',
              '3h ago',
              Colors.orangeAccent,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlert(String msg, String time, Color color) {
    return Row(
      children: [
        Icon(Icons.circle, size: 8, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            msg,
            style: const TextStyle(fontSize: 13, color: Colors.white70),
          ),
        ),
        Text(time, style: const TextStyle(fontSize: 11, color: Colors.white54)),
      ],
    );
  }
}
