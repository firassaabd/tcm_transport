import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tcm_transport/features/onboarding/application/onboarding_controller.dart';
import 'package:tcm_transport/features/onboarding/data/onboarding_slide_model.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import 'widgets/onboarding_slide.dart';
import 'widgets/page_indicator.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // ── Navigation helpers ─────────────────────────

  Future<void> _skip() async {
    final controller = ref.read(onboardingControllerProvider.notifier);
    await controller.completeOnboarding();
    if (mounted) context.go(AppRoutes.login);
  }

  Future<void> _next() async {
    final controller = ref.read(onboardingControllerProvider.notifier);
    final currentPage = ref.read(onboardingControllerProvider);

    if (controller.isLastPage) {
      // Last slide → mark done and navigate to login
      await controller.completeOnboarding();
      if (mounted) context.go(AppRoutes.login);
    } else {
      // Animate PageView to next slide
      controller.nextPage();
      _pageController.animateToPage(
        currentPage + 1,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  // ── Build ──────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final currentPage = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final isLast = controller.isLastPage;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ── TAMTRAK brand header ───────────────
            Padding(
              padding: EdgeInsets.fromLTRB(0, 16.h, 0, 0),
              child: Image.asset(
                'assets/images/logo_wordmark.png',
                height: 28.h,
                fit: BoxFit.contain,
              ),
            ),

            // ── Skip button ───────────────────────
            _SkipButton(onTap: _skip),

            // ── PageView (swipeable slides) ───────
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: kOnboardingSlides.length,
                onPageChanged: (index) {
                  ref
                      .read(onboardingControllerProvider.notifier)
                      .setPage(index);
                },
                itemBuilder: (context, index) {
                  return OnboardingSlide(slide: kOnboardingSlides[index]);
                },
              ),
            ),

            // ── Page indicator ────────────────────
            PageIndicator(
              totalPages: kOnboardingSlides.length,
              currentPage: currentPage,
            ),

            SizedBox(height: 32.h),

            // ── Next / Get Started button ─────────
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _NextButton(
                  key: ValueKey(isLast),
                  label: isLast ? context.l10n.getStarted : context.l10n.nextAction,
                  onTap: _next,
                ),
              ),
            ),

            SizedBox(height: 32.h),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _SkipButton extends StatelessWidget {
  const _SkipButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: EdgeInsets.only(top: 8.h, right: 20.w),
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
            child: Text(
              context.l10n.skipAction,
              style: AppTextStyles.bodyMD.copyWith(
                color: AppColors.grey500,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NextButton extends StatelessWidget {
  const _NextButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56.h,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999.r),
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.buttonLG.copyWith(color: AppColors.white),
        ),
      ),
    );
  }
}
