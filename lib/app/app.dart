import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import 'home_page.dart';

class ProjectAlphaApp extends StatelessWidget {
  const ProjectAlphaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Project Alpha",
      theme: AppTheme.darkTheme,
      home: const HomePage(),
    );
  }
}
