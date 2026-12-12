import 'package:flutter/material.dart';
import '../theme.dart';
import 'home_screen.dart';
import 'payments_screen.dart';
import 'settings_screen.dart';
import 'tenants_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _switchTab(int idx) => setState(() => _index = idx);

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onNavigateTab: _switchTab),
      const TenantsScreen(),
      const PaymentsScreen(),
      const SettingsScreen(),
    ];

    const navItems = [
      [Icons.grid_view_outlined, Icons.grid_view_rounded, 'Home'],
      [Icons.people_outline_rounded, Icons.people_rounded, 'Tenants'],
      [Icons.receipt_long_outlined, Icons.receipt_long_rounded, 'Payments'],
      [Icons.person_outline_rounded, Icons.person_rounded, 'House'],
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 14),
          child: Container(
            height: 68,
            decoration: BoxDecoration(
              color: kOlive,
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: kOliveDark.withValues(alpha: 0.28),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(navItems.length, (i) {
                final sel = _index == i;
                return InkWell(
                  onTap: () => _switchTab(i),
                  borderRadius: BorderRadius.circular(20),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: EdgeInsets.symmetric(
                      horizontal: sel ? 16 : 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: sel
                          ? Colors.white.withValues(alpha: 0.22)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          (sel ? navItems[i][1] : navItems[i][0]) as IconData,
                          color: Colors.white,
                          size: 22,
                        ),
                        if (sel) ...[
                          const SizedBox(width: 7),
                          Text(
                            navItems[i][2] as String,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
