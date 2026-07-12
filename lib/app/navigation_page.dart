import 'package:flutter/material.dart';

import 'home_page.dart';
import '../screens/live_market_page.dart';
import '../screens/portfolio_page.dart';
import '../screens/reports_page.dart';
import '../screens/news_page.dart';
import '../screens/ai_page.dart';
import '../screens/settings_page.dart';

class NavigationPage extends StatefulWidget {
  const NavigationPage({super.key});

  @override
  State<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  int currentIndex = 0;

  final List<Widget> pages = const [
    HomePage(),
    LiveMarketPage(),
    PortfolioPage(),
    ReportsPage(),
    NewsPage(),
    AiPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        type: BottomNavigationBarType.fixed,

        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },

        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: "Home"),

          BottomNavigationBarItem(
            icon: Icon(Icons.show_chart),
            label: "Markets",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: "Portfolio",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: "Reports",
          ),

          BottomNavigationBarItem(icon: Icon(Icons.newspaper), label: "News"),

          BottomNavigationBarItem(icon: Icon(Icons.psychology), label: "AI"),

          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: "Settings",
          ),
        ],
      ),
    );
  }
}
