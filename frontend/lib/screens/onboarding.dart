import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../theme.dart';
import '../widgets/pressable_button.dart';
import '../widgets/safenet_logo.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  final _slides = const [
    _SlideData(
      icon: Icons.link_rounded,
      badgeIcon: Icons.link_rounded,
      title: 'Scan links before you visit',
      body: 'Paste suspicious URLs and get a blended verdict from reputation APIs, heuristics, and AI explanations.',
    ),
    _SlideData(
      icon: Icons.sms_outlined,
      badgeIcon: Icons.chat_bubble_outline_rounded,
      title: 'Check risky messages in seconds',
      body: 'Review urgent texts, fake offers, and scam prompts with a calm interface designed for quick decisions.',
    ),
    _SlideData(
      icon: Icons.auto_awesome_rounded,
      badgeIcon: Icons.insights_outlined,
      title: 'Build safer habits every day',
      body: 'Track your safety score, revisit scan history, and ask the AI assistant for easy next-step guidance.',
    ),
  ];

  Future<void> _finish() async {
    await AppStateScope.of(context).completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(
                        child: SafeNetLogo(
                          markSize: 78,
                          showTagline: true,
                          center: false,
                        ),
                      ),
                      TextButton(
                        onPressed: _finish,
                        child: const Text('Skip'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: _slides.length,
                      onPageChanged: (value) => setState(() => _page = value),
                      itemBuilder: (context, index) {
                        final slide = _slides[index];
                        return SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight - 230,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: double.infinity,
                                  constraints: const BoxConstraints(maxWidth: 320),
                                  padding: const EdgeInsets.all(22),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Colors.white,
                                        Color(0xFFF6FFF8),
                                        Color(0xFFF5FBFF),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(40),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppTheme.primary.withOpacity(0.18),
                                        blurRadius: 28,
                                        offset: const Offset(0, 16),
                                      ),
                                    ],
                                  ),
                                  child: AspectRatio(
                                    aspectRatio: 1,
                                    child: Stack(
                                      children: [
                                        Center(
                                          child: Container(
                                            width: 132,
                                            height: 132,
                                            decoration: BoxDecoration(
                                              gradient: AppTheme.heroGradient,
                                              borderRadius: BorderRadius.circular(38),
                                            ),
                                            child: Icon(
                                              slide.icon,
                                              color: Colors.white,
                                              size: 62,
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          top: 12,
                                          right: 12,
                                          child: Container(
                                            width: 52,
                                            height: 52,
                                            decoration: BoxDecoration(
                                              color: AppTheme.primary.withOpacity(0.12),
                                              borderRadius: BorderRadius.circular(18),
                                            ),
                                            child: Icon(
                                              slide.badgeIcon,
                                              color: AppTheme.primary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 28),
                                Text(
                                  slide.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(fontSize: 38),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  slide.body,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _slides.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: _page == index ? 30 : 10,
                        height: 10,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: _page == index
                              ? AppTheme.primary
                              : AppTheme.primary.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  PressableButton(
                    label: _page == _slides.length - 1
                        ? 'Enter SafeNet'
                        : 'Next',
                    icon: _page == _slides.length - 1
                        ? Icons.arrow_forward_rounded
                        : Icons.chevron_right_rounded,
                    onPressed: () async {
                      if (_page == _slides.length - 1) {
                        await _finish();
                        return;
                      }
                      await _controller.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SlideData {
  const _SlideData({
    required this.icon,
    required this.badgeIcon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final IconData badgeIcon;
  final String title;
  final String body;
}
