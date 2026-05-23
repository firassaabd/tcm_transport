import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../data/onboarding_slide_model.dart';

part 'onboarding_controller.g.dart';

/// Manages the current onboarding page index.
/// Also persists the "onboarding done" flag on completion.
@riverpod
class OnboardingController extends _$OnboardingController {
  @override
  int build() => 0; // start at page 0

  /// Total number of slides.
  int get totalPages => kOnboardingSlides.length;

  bool get isLastPage => state == totalPages - 1;

  /// Advance to the next slide.
  void nextPage() {
    if (!isLastPage) state = state + 1;
  }

  /// Jump to a specific page (used by PageView's onPageChanged).
  void setPage(int index) => state = index;

  /// Mark onboarding as complete in SharedPreferences.
  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefOnboardingDone, true);
  }
}
