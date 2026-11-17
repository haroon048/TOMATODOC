import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../../../app/theme/app_colors.dart';

class ScanningAnimation extends StatelessWidget {
  final String stepMessage;

  const ScanningAnimation({
    super.key,
    required this.stepMessage,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SpinKitCubeGrid(
          color: isDark ? AppColors.gold : AppColors.primary,
          size: 64.0,
        ),
        const SizedBox(height: 32),
        Text(
          stepMessage,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.gold : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
