import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/core/l10n/l10n_extension.dart';
import 'package:tcm_transport/core/l10n/language_controller.dart';
import 'package:tcm_transport/features/client/profile/application/profile_controller.dart';
import 'package:tcm_transport/features/client/profile/data/models/profile_model.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';
import 'package:tcm_transport/shared/theme/app_text_styles.dart';
import 'personal_information_page.dart' show ProfileBackButton;

// ─────────────────────────────────────────────────────────────────────────────
// Language data
// ─────────────────────────────────────────────────────────────────────────────

class LanguageOption {
  const LanguageOption({
    required this.code,
    required this.name,
    required this.nativeName,
  });
  final String code;
  final String name;
  final String nativeName;
}

const kLanguages = [
  LanguageOption(code: 'fr', name: 'French', nativeName: 'Français'),
  LanguageOption(code: 'en', name: 'English', nativeName: 'English'),
  LanguageOption(code: 'de', name: 'German', nativeName: 'Deutsch'),
  LanguageOption(code: 'es', name: 'Spanish', nativeName: 'Español'),
  LanguageOption(code: 'it', name: 'Italian', nativeName: 'Italiano'),
  LanguageOption(code: 'se', name: 'Swedish', nativeName: 'Svenska'),
];

// ─────────────────────────────────────────────────────────────────────────────
// Page
// ─────────────────────────────────────────────────────────────────────────────

class LanguagePage extends ConsumerStatefulWidget {
  const LanguagePage({super.key});

  @override
  ConsumerState<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends ConsumerState<LanguagePage> {
  String _selected = 'en';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileProvider).value;
    if (profile != null) _selected = profile.language;
  }

  Future<void> _select(String code) async {
    if (_saving || code == _selected) return;
    setState(() {
      _selected = code;
      _saving = true;
    });

    try {
      await ref
          .read(profileProvider.notifier)
          .updateProfile(ProfileUpdateRequest(language: code));
      await ref.read(languageControllerProvider.notifier).setLocale(code);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.failedUpdateLanguage),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 3,
        shadowColor: const Color(0x1A0F172A),
        leading: const ProfileBackButton(),
        title: Text(
          context.l10n.languagePageTitle,
          style: AppTextStyles.headingSM.copyWith(
            color: AppColors.slate900,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.pagePadding,
                vertical: 20.h,
              ),
              itemCount: kLanguages.length,
              separatorBuilder: (_, _) => SizedBox(height: 10.h),
              itemBuilder: (_, i) {
                final lang = kLanguages[i];
                final isSelected = _selected == lang.code;
                return _LanguageTile(
                  language: lang,
                  isSelected: isSelected,
                  isSaving: _saving && isSelected,
                  onTap: () => _select(lang.code),
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.pagePadding,
              8.h,
              AppSpacing.pagePadding,
              24.h + MediaQuery.of(context).padding.bottom,
            ),
            child: Text(
              context.l10n.languagePrefNote,
              style: AppTextStyles.bodySM.copyWith(
                color: AppColors.slate400,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

String _localizedLangName(BuildContext context, String code, String fallback) {
  final l = context.l10n;
  return switch (code) {
    'fr' => l.langFrench,
    'en' => l.langEnglish,
    'de' => l.langGerman,
    'es' => l.langSpanish,
    'it' => l.langItalian,
    'se' => l.langSwedish,
    _ => fallback,
  };
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.language,
    required this.isSelected,
    required this.isSaving,
    required this.onTap,
  });
  final LanguageOption language;
  final bool isSelected;
  final bool isSaving;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary50 : AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.slate200,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 22.w,
              height: 22.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.primary : AppColors.white,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.slate300,
                  width: isSelected ? 0 : 1.5,
                ),
              ),
              child: isSaving
                  ? Padding(
                      padding: EdgeInsets.all(4.w),
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                  : isSelected
                      ? Icon(
                          Icons.check_rounded,
                          size: 13.sp,
                          color: AppColors.white,
                        )
                      : null,
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _localizedLangName(context, language.code, language.name),
                    style: AppTextStyles.labelLG.copyWith(
                      color: isSelected ? AppColors.primary : AppColors.slate900,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    language.nativeName,
                    style: AppTextStyles.bodySM.copyWith(
                      color: AppColors.slate400,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
