import 'package:flutter/material.dart';

import 'contacts_screen.dart';
import 'dashboard_screen.dart';
import 'purchases_screen.dart';
import 'reports_screen.dart';
import 'sales_screen.dart';

/// الهيكل الرئيسي: شريط تنقل تحت فيه 5 شاشات
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(onGo: (i) => setState(() => _i = i)),
      const SalesScreen(),
      const PurchasesScreen(),
      const ContactsScreen(),
      const ReportsScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _i, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: (i) => setState(() => _i = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.north_east), label: 'المبيعات'),
          NavigationDestination(icon: Icon(Icons.south_west), label: 'المشتريات'),
          NavigationDestination(icon: Icon(Icons.people_alt_outlined), selectedIcon: Icon(Icons.people_alt), label: 'الحسابات'),
          NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: 'التقارير'),
        ],
      ),
    );
  }
}
