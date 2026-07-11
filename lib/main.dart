import 'package:flutter/material.dart';
import 'app/navigation_page.dart';

void main() {
  runApp(const ProjectAlpha());
}

class ProjectAlpha extends StatelessWidget {
  const ProjectAlpha({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Project Alpha',
      theme: ThemeData.dark(),
      home: const NavigationPage(),
    );
  }
}