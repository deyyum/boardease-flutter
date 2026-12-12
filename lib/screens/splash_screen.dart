import 'package:flutter/material.dart';
import '../theme.dart';
import 'main_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  int _page = 0;

  final List<Map<String, String>> _slides = const [
    {
      'image': 'assets/images/house.png',
      'title': 'Manage Your\nBoarding House',
      'subtitle': 'Track rooms, tenants, and monthly rent\nin one calm, organized space',
    },
    {
      'image': 'assets/images/calendar.png',
      'title': 'Never Miss a\nRent Due Date',
      'subtitle': 'See paid, unpaid, and overdue rooms\nat a single glance every month',
    },
    {
      'image': 'assets/images/tea.png',
      'title': 'Stress-Free\nRent Collection',
      'subtitle': 'Record payments in seconds with\ndigital receipts and 6-month insights',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_page];

    return Scaffold(
      backgroundColor: kAlabaster,
      body: Column(
        children: [
          // Top warm alabaster illustration canvas
          Expanded(
            flex: 11,
            child: SafeArea(
              bottom: false,
              child: GestureDetector(
                onHorizontalDragEnd: (details) {
                  if ((details.primaryVelocity ?? 0) < 0 && _page < 2) {
                    setState(() => _page++);
                  } else if ((details.primaryVelocity ?? 0) > 0 && _page > 0) {
                    setState(() => _page--);
                  }
                },
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    child: Padding(
                      key: ValueKey(_page),
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                      child: Image.asset(
                        slide['image']!,
                        height: 255,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Bottom curved white arch container matching reference Screen 1
          Expanded(
            flex: 10,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.elliptical(240, 68),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(32, 30, 32, 32),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    // Pagination dots (Terracotta active, Sage inactive)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (i) {
                        final active = _page == i;
                        return GestureDetector(
                          onTap: () => setState(() => _page = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: active ? 18 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: active ? kTerracotta : kGreige,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        );
                      }),
                    ),
                    const Spacer(),
                    Text(
                      slide['title']!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: kInk,
                        height: 1.18,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      slide['subtitle']!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: kMuted,
                        height: 1.45,
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: kOlive,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => const MainShell()),
                          );
                        },
                        child: const Text(
                          'Get Started',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
