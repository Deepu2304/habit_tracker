import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme.dart';
import 'home.dart';
import 'stats.dart';
import 'groups.dart';
import 'tracker.dart';
import 'settings/settings_main.dart';

class NavShell extends StatefulWidget {
  const NavShell({super.key});
  @override
  State<NavShell> createState() => _NavShellState();
}

class _NavShellState extends State<NavShell> {
  int _tab = 0;

  static const _icons = [
    Icons.home_rounded,
    Icons.bar_chart_rounded,
    Icons.people_rounded,
    Icons.grid_view_rounded,
    Icons.settings_rounded,
  ];

  final _screens = const [
    HomeScreen(),
    StatsScreen(),
    GroupScreen(),
    TrackerScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;

    return Scaffold(
      backgroundColor: th.bg(dark),
      body: IndexedStack(index: _tab, children: _screens),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                color: th.surface(dark).withOpacity(0.85),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: th.glassBorder(dark)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 24,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(5, (i) {
                  final active = _tab == i;
                  return GestureDetector(
                    onTap: () => setState(() => _tab = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? accent.withOpacity(0.15)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        _icons[i],
                        color: active ? accent : th.textSec(dark),
                        size: 22,
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
