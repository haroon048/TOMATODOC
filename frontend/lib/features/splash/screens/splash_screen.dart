import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/theme/app_colors.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/screens/email_verification_screen.dart';
import '../../auth/screens/login_screen.dart';
import '../../navigation/screens/main_navigation_screen.dart';
import '../../onboarding/providers/onboarding_provider.dart';
import '../../onboarding/screens/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    _controller.forward();
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    final onboarding = context.read<OnboardingProvider>();
    final auth = context.read<AuthProvider>();
    await onboarding.loadFirstRunFlag();
    await auth.loadGuestMode();
    await auth.reloadUser();
    await Future.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;

    final Widget next;
    if (onboarding.isFirstRun) {
      next = const OnboardingScreen();
    } else if (auth.isLoggedIn &&
        !auth.isGuest &&
        !auth.isEmailVerified) {
      next = EmailVerificationScreen(
        email: auth.user?.email ?? '',
        isEntry: true,
      );
    } else if (auth.isLoggedIn || auth.isGuest) {
      next = const MainNavigationScreen();
    } else {
      next = const LoginScreen(isEntry: true);
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, __, ___) => next,
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Widget> _leafMotifs() {
    const motifColor = Colors.white;
    Widget motif({
      double? left,
      double? right,
      double? top,
      double? bottom,
      required double size,
      required double angle,
      double opacity = 0.05,
    }) {
      return Positioned(
        left: left,
        right: right,
        top: top,
        bottom: bottom,
        child: Transform.rotate(
          angle: angle,
          child: Icon(
            Icons.eco_outlined,
            size: size,
            color: motifColor.withValues(alpha: opacity),
          ),
        ),
      );
    }

    return [
      motif(left: 18, top: 64, size: 84, angle: -0.5),
      motif(right: 24, top: 150, size: 64, angle: 0.6),
      motif(left: -16, top: 330, size: 72, angle: 0.4),
      motif(right: -10, top: 470, size: 92, angle: -0.7),
      motif(left: 36, bottom: 150, size: 66, angle: 0.9),
      motif(right: 40, bottom: 60, size: 78, angle: -0.4),
      motif(left: 140, top: 210, size: 46, angle: 0.3, opacity: 0.04),
      motif(right: 150, bottom: 210, size: 48, angle: -0.9, opacity: 0.04),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.heroGradientEnd,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.splashGradientStart, AppColors.heroGradientEnd],
            stops: [0.0, 0.7],
          ),
        ),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ..._leafMotifs(),
              Center(
                child: Container(
                  width: 320,
                  height: 320,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.primary.withValues(alpha: 0.32),
                        AppColors.primary.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 168,
                    height: 168,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(44),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.35),
                          blurRadius: 32,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(44),
                      child: Image.asset(
                        'assets/images/logo.webp',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'TOMATODOC',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Tomato Leaf Disease Detection',
                    style: TextStyle(
                      color: AppColors.splashAccent,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
