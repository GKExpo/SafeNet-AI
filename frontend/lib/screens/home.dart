import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/safenet_logo.dart';
import 'chat.dart';
import 'dashboard.dart';
import 'history.dart';
import 'scanner.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _pageController = PageController();
  int _index = 0;

  final List<_PageMeta> _pages = const [
    _PageMeta('Smart Scanner', 'Review links and messages with calm clarity.'),
    _PageMeta('Risk Dashboard', 'Keep tabs on your digital safety rhythm.'),
    _PageMeta('AI Assistant', 'Ask questions and get quick, plain-language guidance.'),
    _PageMeta('Scan History', 'Revisit past checks and confirm what changed.'),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final meta = _pages[_index];
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        toolbarHeight: 84,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(meta.title),
            const SizedBox(height: 4),
            Text(
              meta.subtitle,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.pageGradient),
        child: Column(
          children: [
            _HeroBanner(index: _index),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (value) => setState(() => _index = value),
                children: const [
                  ScannerScreen(),
                  DashboardScreen(),
                  ChatScreen(),
                  HistoryScreen(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (value) {
              setState(() => _index = value);
              _pageController.animateToPage(
                value,
                duration: const Duration(milliseconds: 380),
                curve: Curves.easeOutCubic,
              );
            },
            destinations: const [
              NavigationDestination(icon: Icon(Icons.verified_user_outlined), label: 'Scan'),
              NavigationDestination(icon: Icon(Icons.pie_chart_outline_rounded), label: 'Dashboard'),
              NavigationDestination(icon: Icon(Icons.chat_bubble_outline_rounded), label: 'Chat'),
              NavigationDestination(icon: Icon(Icons.history_rounded), label: 'History'),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final messages = [
      'Scan before you tap, reply, or share.',
      'A softer dashboard for safer browsing habits.',
      'Get practical answers without the security jargon.',
      'Your recent scan trail stays neatly organized.',
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: AppTheme.heroGradient,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6BC188).withOpacity(0.22),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.22),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Center(
                child: SafeNetLogoMark(size: 38),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                messages[index],
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageMeta {
  const _PageMeta(this.title, this.subtitle);

  final String title;
  final String subtitle;
}
