import 'package:flutter/material.dart';
import 'package:atradeassessment/screens/holdingscreen.dart';
import 'package:atradeassessment/screens/livepricesscreen.dart';
import 'package:atradeassessment/screens/watchlistpage.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  late final List<Widget> screens;

  @override
  void initState() {
    super.initState();

    screens = [
      LivePricesScreen(),
      WatchlistScreen(),
      HoldingsScreen(
        onExploreStocks: () {
          setState(() {
            selectedIndex = 0;
          });
        },
      ),
    ];
  }

  final List<NavigationDestination> destinations = const [
    NavigationDestination(
      icon: Icon(Icons.show_chart_rounded),
      selectedIcon: Icon(Icons.show_chart_rounded),
      label: 'Markets',
    ),
    NavigationDestination(
      icon: Icon(Icons.star_border_rounded),
      selectedIcon: Icon(Icons.star_rounded),
      label: 'Watchlist',
    ),
    NavigationDestination(
      icon: Icon(Icons.account_balance_wallet_outlined),
      selectedIcon: Icon(Icons.account_balance_wallet_rounded),
      label: 'Portfolio',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1020),

      body: IndexedStack(index: selectedIndex, children: screens),

      bottomNavigationBar: NavigationBar(
        height: 70,
        // backgroundColor: const Color(0xFF151D33),
        // indicatorColor: const Color(0xFF7047FF).withOpacity(0.20),
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: destinations,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
    );
  }
}
