import 'package:flutter/material.dart';

import '../services/world_direction_service.dart';

class WorldDirectionCard extends StatelessWidget {
  const WorldDirectionCard({super.key});

  @override
  Widget build(BuildContext context) {
    final data = WorldDirectionService.report();

    return Card(
      color: const Color(0xFF1A2238),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.public,
                    color: Colors.lightBlueAccent),
                SizedBox(width: 10),
                Text(
                  "WORLD DIRECTION",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              data["direction"],
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.greenAccent,
              ),
            ),
            const SizedBox(height: 10),
            Text("Confidence : ${data["confidence"]}"),
            Text("Action : ${data["action"]}"),
            Text("Score : ${data["score"]}/100"),
          ],
        ),
      ),
    );
  }
}