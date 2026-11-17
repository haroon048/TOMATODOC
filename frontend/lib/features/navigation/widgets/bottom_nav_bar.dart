import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

/// Modern floating pill navigation bar: a rounded pill floating above
/// the content with a soft shadow, Material 3 style active indicator
/// (tinted pill behind the active icon + label) and the Scan action as
/// a raised gradient circle in the centre.
/// [labels] is [home, guide, history, settings] — the Scan centre
/// button has no label. Tab indices follow MainNavigationScreen:
/// Home 0, Scan 1, Guide 2, History 3, Settings 4.
class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isDark;
  final List<String> labels;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.isDark,
    required this.labels,
  });

  Widget _navItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required Color activeColor,
    required Color unselectedColor,
  }) {
    final isActive = currentIndex == index;
    final color = isActive ? activeColor : unselectedColor;
    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 52,
              height: 30,
              decoration: BoxDecoration(
                color: isActive
                    ? activeColor.withValues(alpha: 0.14)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                isActive ? activeIcon : icon,
                color: color,
                size: 23,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight:
                    isActive ? FontWeight.bold : FontWeight.normal,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scanButton() {
    final isActive = currentIndex == 1;
    return Expanded(
      child: Center(
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: isDark
                ? const LinearGradient(
                    colors: [AppColors.gold, AppColors.goldDark],
                  )
                : const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryDark],
                  ),
            shape: BoxShape.circle,
            border: Border.all(
              color: isDark ? AppColors.darkCard : Colors.white,
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? AppColors.gold.withValues(alpha: 0.4)
                    : AppColors.primary.withValues(alpha: 0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onTap(1),
              child: Icon(
                Icons.center_focus_strong_rounded,
                color: isDark ? AppColors.textPrimary : Colors.white,
                size: isActive ? 30 : 28,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final navBgColor = isDark ? AppColors.textPrimary : AppColors.surface;
    final navBorderColor =
        isDark ? AppColors.darkCard : AppColors.cardBorder;
    final activeColor = isDark ? AppColors.gold : AppColors.primary;
    final unselectedColor =
        isDark ? AppColors.textSecondary : AppColors.textMuted;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            color: navBgColor,
            borderRadius: BorderRadius.circular(34),
            border: Border.all(color: navBorderColor, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black45
                    : Colors.black.withValues(alpha: 0.12),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              _navItem(
                index: 0,
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: labels[0],
                activeColor: activeColor,
                unselectedColor: unselectedColor,
              ),
              _navItem(
                index: 2,
                icon: Icons.menu_book_outlined,
                activeIcon: Icons.menu_book_rounded,
                label: labels[1],
                activeColor: activeColor,
                unselectedColor: unselectedColor,
              ),
              _scanButton(),
              _navItem(
                index: 3,
                icon: Icons.history_outlined,
                activeIcon: Icons.history_rounded,
                label: labels[2],
                activeColor: activeColor,
                unselectedColor: unselectedColor,
              ),
              _navItem(
                index: 4,
                icon: Icons.settings_outlined,
                activeIcon: Icons.settings_rounded,
                label: labels[3],
                activeColor: activeColor,
                unselectedColor: unselectedColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
