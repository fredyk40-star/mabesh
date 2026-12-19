import 'package:flutter/material.dart';

import '../../core/state/app_refresh.dart';
import '../../core/theme/gmpc_theme.dart';
import '../../data/local/app_database.dart';
import '../dashboard/dashboard_screen.dart';
import '../members/members_screen.dart';
import '../more/more_screen.dart';
import '../reports/reports_screen.dart';
import '../welfare/welfare_screen.dart';

/// Main app shell with a bottom tab bar: Home, Welfare, Members, Reports, More.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.year, required this.database});

  final int year;
  final AppDatabase database;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final _refresh = AppRefresh();
  late int _year = widget.year;
  int _index = 0;

  @override
  void dispose() {
    _refresh.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (_index == index) return;
    setState(() => _index = index);
  }

  void _changeYear(int year) {
    if (year == _year) return;
    setState(() => _year = year);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GmpcColors.surface,
      body: IndexedStack(
        index: _index,
        children: [
          DashboardScreen(
            year: _year,
            database: widget.database,
            refresh: _refresh,
            onOpenTab: _goTo,
            onYearChange: _changeYear,
            active: _index == 0,
          ),
          WelfareScreen(
            year: _year,
            database: widget.database,
            refresh: _refresh,
            onYearChange: _changeYear,
          ),
          MembersScreen(
            year: _year,
            database: widget.database,
            refresh: _refresh,
            onYearChange: _changeYear,
          ),
          ReportsScreen(
            year: _year,
            database: widget.database,
            refresh: _refresh,
            onYearChange: _changeYear,
          ),
          MoreScreen(
            year: _year,
            database: widget.database,
            refresh: _refresh,
            onYearChange: _changeYear,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goTo,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.space_dashboard_outlined),
            selectedIcon: Icon(Icons.space_dashboard),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.payments_outlined),
            selectedIcon: Icon(Icons.payments),
            label: 'Welfare',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Members',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Reports',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'More',
          ),
        ],
      ),
    );
  }
}
