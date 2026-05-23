import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../../shared/theme/app_colors.dart';
import '../../../../../../shared/theme/app_text_styles.dart';
import '../../data/onboarding_slide_model.dart';

/// Renders a single onboarding slide — illustration on top, text below.
class OnboardingSlide extends StatelessWidget {
  const OnboardingSlide({super.key, required this.slide});

  final OnboardingSlideModel slide;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ── Illustration area ───────────────────────
        Expanded(
          flex: 5,
          child: Center(
            child: SvgPicture.asset(
              slide.assetPath,
              width: 300.w,
              height: 300.w,
              fit: BoxFit.contain,
              // Shows a soft placeholder while asset loads
              placeholderBuilder: (_) => _IllustrationPlaceholder(),
            ),
          ),
        ),

        // ── Text area ───────────────────────────────
        Expanded(
          flex: 3,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 32.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(height: 8.h),

                // Title
                Text(
                  slide.title,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.headingXL.copyWith(
                    color: AppColors.grey900,
                    height: 1.25,
                  ),
                ),

                SizedBox(height: 16.h),

                // Subtitle
                Text(
                  slide.subtitle,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMD.copyWith(
                    color: AppColors.grey500,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Shown while the SVG asset is loading.
class _IllustrationPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200.w,
      height: 200.w,
      decoration: BoxDecoration(
        color: AppColors.grey100,
        borderRadius: BorderRadius.circular(24.r),
      ),
    );
  }
}
