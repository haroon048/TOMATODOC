import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_button.dart';
import '../../auth/screens/login_screen.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/onboarding_page.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish(BuildContext context) async {
    await context.read<OnboardingProvider>().completeOnboarding();
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen(isEntry: true)),
    );
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  Widget _stepCard({
    required IconData icon,
    required String label,
    required bool isDark,
    Widget? iconOverride,
  }) {
    return Expanded(
      child: Container(
        height: 96,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.primaryLight,
          borderRadius: BorderRadius.circular(24),
          border: isDark
              ? Border.all(color: AppColors.darkCardBorder, width: 1)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            iconOverride ??
                Icon(icon, size: 28, color: AppColors.primary),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.primaryDark,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _treatIcon() {
    return SizedBox(
      width: 28,
      height: 28,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.eco_rounded, size: 26, color: AppColors.primary),
          Positioned.directional(
            textDirection: Directionality.of(context),
            end: -4,
            bottom: -2,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: const Icon(
                Icons.add_rounded,
                size: 10,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final items = OnboardingProvider.itemsFor(loc);
    final provider = context.watch<OnboardingProvider>();
    final isLast = provider.currentPage == items.length - 1;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/logo.webp',
                    width: 40,
                    height: 40,
                  ),
                  const SizedBox(width: 10),
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                      children: [
                        TextSpan(
                          text: 'TOMATO',
                          style: TextStyle(
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.primaryDark,
                          ),
                        ),
                        const TextSpan(
                          text: 'DOC',
                          style: TextStyle(color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => _finish(context),
                    style: TextButton.styleFrom(
                      backgroundColor: isDark
                          ? AppColors.darkCard
                          : AppColors.primaryLight,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      loc.translate('btn_skip'),
                      style: TextStyle(
                        color: isDark ? AppColors.gold : AppColors.primaryDark,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: items.length,
                onPageChanged: provider.setPage,
                itemBuilder: (context, index) {
                  return OnboardingPage(item: items[index]);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  _stepCard(
                    icon: Icons.crop_free_rounded,
                    label: loc.translate('nav_scan'),
                    isDark: isDark,
                  ),
                  const SizedBox(width: 10),
                  _stepCard(
                    icon: Icons.search_rounded,
                    label: loc.translate('step_detect'),
                    isDark: isDark,
                  ),
                  const SizedBox(width: 10),
                  _stepCard(
                    icon: Icons.eco_rounded,
                    label: loc.translate('step_treat'),
                    isDark: isDark,
                    iconOverride: _treatIcon(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                items.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: provider.currentPage == index ? 28 : 8,
                  decoration: BoxDecoration(
                    color: provider.currentPage == index
                        ? AppColors.primary
                        : AppColors.primary.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: AppButton(
                text: isLast
                    ? loc.translate('btn_get_started')
                    : loc.translate('btn_next'),
                icon: isLast ? Icons.check_rounded : Icons.arrow_forward_rounded,
                onPressed: () {
                  if (isLast) {
                    _finish(context);
                  } else {
                    _goToPage(provider.currentPage + 1);
                  }
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
