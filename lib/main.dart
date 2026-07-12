import 'package:flutter/material.dart';
import 'app/navigation_page.dart';
import 'utils/app_theme.dart';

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
      theme: AppTheme.darkTheme,
      home: const NavigationPage(),
    );
  }
}
