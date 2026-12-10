import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../app_theme.dart';
import '../l10n/app_strings.dart';
import '../widgets/islamic_pattern.dart';
import 'home_screen.dart';
import 'onboarding_screen.dart';

/// Dual Splash Screen berurutan sesuai standar F7 Developer:
/// 1. Splash screen Taqwa (emblem lentera + kaligrafi + tagline)
/// 2. Splash screen F7 Developer (aset resmi `assets/brand/f7_splash_portrait.png`)
/// Lalu berpindah mulus ke Onboarding (perdana) atau HomeScreen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const onboardingKey = 'siraj_onboarding_done';

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _nameFade;
  late final Animation<double> _taglineFade;
  Timer? _phaseTimer;
  Timer? _goTimer;
  bool _showF7Brand = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400))
      ..forward();
    _logoScale = Tween(begin: 0.62, end: 1.0).animate(CurvedAnimation(
        parent: _c,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack)));
    _logoFade = Tween(begin: 0.0, end: 1.0).animate(CurvedAnimation(
        parent: _c, curve: const Interval(0.0, 0.35, curve: Curves.easeOut)));
    _nameFade = CurvedAnimation(
        parent: _c,
        curve: const Interval(0.30, 0.68, curve: Curves.easeOut));
    _taglineFade = CurvedAnimation(
        parent: _c,
        curve: const Interval(0.55, 0.92, curve: Curves.easeOut));

    // Fase 1 -> Fase 2 (F7 Developer)
    _phaseTimer = Timer(const Duration(milliseconds: 1850), () {
      if (mounted) setState(() => _showF7Brand = true);
    });
    // Fase 2 -> Beranda / Onboarding
    _goTimer = Timer(const Duration(milliseconds: 3400), _go);
  }

  @override
  void dispose() {
    _phaseTimer?.cancel();
    _goTimer?.cancel();
    _c.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    final prefs = await SharedPreferences.getInstance();
    final done = prefs.getBool(SplashScreen.onboardingKey) ?? false;
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 550),
        pageBuilder: (_, _, _) =>
            done ? const HomeScreen() : const OnboardingScreen(),
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF051E16),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: _showF7Brand ? _f7Splash() : _taqwaSplash(),
      ),
    );
  }

  Widget _taqwaSplash() {
    return Container(
      key: const ValueKey('splash_taqwa'),
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.25),
          radius: 1.25,
          colors: [Color(0xFF176E52), Color(0xFF051E16)],
        ),
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: IslamicPattern()),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FadeTransition(
                  opacity: _logoFade,
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: Container(
                      width: 190,
                      height: 190,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            SirajTheme.gold.withValues(alpha: 0.22),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Center(
                        child: Image.asset(
                          'assets/icon/siraj_icon_fg.png',
                          width: 168,
                          height: 168,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                FadeTransition(
                  opacity: _nameFade,
                  child: SlideTransition(
                    position:
                        Tween(begin: const Offset(0, 0.3), end: Offset.zero)
                            .animate(_nameFade),
                    child: const Column(
                      children: [
                        Text(
                          'تَقْوَى',
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 30,
                            height: 1.6,
                            color: SirajTheme.goldSoft,
                          ),
                        ),
                        Text(
                          'TAQWA',
                          style: TextStyle(
                            fontFamily: 'Spectral',
                            fontSize: 34,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 12,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 14),
                        GoldOrnament(width: 46),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FadeTransition(
                  opacity: _taglineFade,
                  child: Text(
                    l10n.t('appTagline'),
                    style: TextStyle(
                      fontSize: 14.5,
                      letterSpacing: 0.4,
                      color: Colors.white.withValues(alpha: 0.78),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _f7Splash() {
    return Container(
      key: const ValueKey('splash_f7'),
      width: double.infinity,
      height: double.infinity,
      color: const Color(0xFF0A0E17),
      child: Image.asset(
        'assets/brand/f7_splash_portrait.png',
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      ),
    );
  }
}
