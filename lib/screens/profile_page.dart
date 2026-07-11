import 'package:flutter/material.dart';

import '../services/firebase_service.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1020),
      appBar: AppBar(
        title: const Text("Profile"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            const CircleAvatar(
              radius: 50,
              backgroundColor: Colors.blueAccent,
              child: Icon(
                Icons.person,
                size: 60,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              FirebaseService.userName,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              FirebaseService.email,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 30),

            Card(
              color: const Color(0xFF1A2238),
              child: const ListTile(
                leading: Icon(Icons.workspace_premium),
                title: Text("Project Alpha Premium"),
                subtitle: Text("Version 1.0"),
              ),
            ),

            const SizedBox(height: 15),

            Card(
              color: const Color(0xFF1A2238),
              child: const ListTile(
                leading: Icon(Icons.analytics),
                title: Text("AI Dashboard"),
                subtitle: Text("Live Market Analysis"),
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await FirebaseService.signOut();

                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                },
                icon: const Icon(Icons.logout),
                label: const Text("Logout"),
              ),
            ),

          ],
        ),
      ),
    );
  }
}