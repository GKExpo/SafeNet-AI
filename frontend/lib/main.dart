import 'package:flutter/material.dart';

import 'screens/home.dart';
import 'screens/onboarding.dart';
import 'services/app_state.dart';
import 'services/local_store.dart';
import 'theme.dart';
import 'widgets/safenet_logo.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    SafeNetRoot(
      appState: AppState(
        localStore: LocalStore(),
      ),
    ),
  );
}

class SafeNetRoot extends StatefulWidget {
  const SafeNetRoot({
    super.key,
    required this.appState,
  });

  final AppState appState;

  @override
  State<SafeNetRoot> createState() => _SafeNetRootState();
}

class _SafeNetRootState extends State<SafeNetRoot> {
  late final Future<void> _bootstrap;

  @override
  void initState() {
    super.initState();
    _bootstrap = widget.appState.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: widget.appState,
      child: AnimatedBuilder(
        animation: widget.appState,
        builder: (context, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'SafeNet AI - Smart Cybersecurity Assistant',
          theme: AppTheme.lightTheme,
          home: FutureBuilder<void>(
            future: _bootstrap,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const SplashScreen();
              }
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final offset = Tween<Offset>(
                    begin: const Offset(0.0, 0.04),
                    end: Offset.zero,
                  ).animate(animation);
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(position: offset, child: child),
                  );
                },
                child: widget.appState.onboardingComplete
                    ? const HomeScreen(key: ValueKey('home'))
                    : const OnboardingScreen(key: ValueKey('onboarding')),
              );
            },
          ),
        ),
      ),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.pageGradient),
        child: Stack(
          children: [
            const Positioned(
              top: -120,
              right: -40,
              child: _GlowOrb(
                size: 260,
                color: Color(0xFFBEE8FF),
              ),
            ),
            const Positioned(
              bottom: -80,
              left: -60,
              child: _GlowOrb(
                size: 220,
                color: Color(0xFFC9F3D6),
              ),
            ),
            Center(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 34),
                decoration: AppTheme.softCardDecoration(
                  radius: BorderRadius.circular(34),
                  color: Colors.white.withOpacity(0.9),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SafeNetLogo(markSize: 164),
                    const SizedBox(height: 18),
                    Text(
                      'Protecting links, messages, and digital peace of mind.',
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: 210,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: const LinearProgressIndicator(minHeight: 8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withOpacity(0.65),
            color.withOpacity(0),
          ],
        ),
      ),
    );
  }
}
