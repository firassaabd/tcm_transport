import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/features/client/profile/application/profile_controller.dart';
import 'package:tcm_transport/features/client/profile/data/models/profile_model.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';
import 'package:tcm_transport/shared/theme/app_text_styles.dart';
import 'package:tcm_transport/shared/widgets/auth_form_widgets.dart';
import '../../../../core/l10n/l10n_extension.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Country list — defined locally, no external import needed
// ─────────────────────────────────────────────────────────────────────────────

const kProfileCountries = [
  'Algeria',
  'Morocco',
  'Tunisia',
  'Libya',
  'Egypt',
  'France',
  'Spain',
  'Italy',
  'Germany',
  'Belgium',
  'Netherlands',
  'United Kingdom',
  'Sweden',
  'Other',
];

// ─────────────────────────────────────────────────────────────────────────────
// Page
// ─────────────────────────────────────────────────────────────────────────────

class PersonalInformationPage extends ConsumerStatefulWidget {
  const PersonalInformationPage({super.key});

  @override
  ConsumerState<PersonalInformationPage> createState() =>
      _PersonalInformationPageState();
}

class _PersonalInformationPageState
    extends ConsumerState<PersonalInformationPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _firstNameCtrl;
  late final TextEditingController _lastNameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _streetCtrl;
  late final TextEditingController _postalCtrl;
  late final TextEditingController _cityCtrl;
  String _selectedCountry = 'France';

  bool _hasChanges = false;
  bool _initialized = false;
  bool _saving = false;

  void _initFromProfile(dynamic profile) {
    if (_initialized || profile == null) return;
    _initialized = true;

    final address = profile.user.addresses.isNotEmpty
        ? profile.user.addresses.first
        : null;

    _firstNameCtrl = TextEditingController(text: profile.firstName);
    _lastNameCtrl = TextEditingController(text: profile.lastName);
    _phoneCtrl = TextEditingController(text: profile.phone);
    _emailCtrl = TextEditingController(text: profile.email);
    _streetCtrl = TextEditingController(text: address?.address ?? '');
    _postalCtrl = TextEditingController(text: address?.postalCode ?? '');
    _cityCtrl = TextEditingController(text: address?.city ?? '');
    _selectedCountry = address?.country ?? 'France';

    for (final c in [
      _firstNameCtrl,
      _lastNameCtrl,
      _phoneCtrl,
      _emailCtrl,
      _streetCtrl,
      _postalCtrl,
      _cityCtrl,
    ]) {
      c.addListener(() => setState(() => _hasChanges = true));
    }
  }

  @override
  void dispose() {
    if (_initialized) {
      for (final c in [
        _firstNameCtrl,
        _lastNameCtrl,
        _phoneCtrl,
        _emailCtrl,
        _streetCtrl,
        _postalCtrl,
        _cityCtrl,
      ]) {
        c.dispose();
      }
    }
    super.dispose();
  }

  Future<void> _onSave() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);

    final req = ProfileUpdateRequest(
      firstName: _firstNameCtrl.text.trim(),
      lastName: _lastNameCtrl.text.trim(),
      mobile: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
      address: _streetCtrl.text.trim().isEmpty ? null : _streetCtrl.text.trim(),
      postalCode: _postalCtrl.text.trim().isEmpty
          ? null
          : _postalCtrl.text.trim(),
      city: _cityCtrl.text.trim().isEmpty ? null : _cityCtrl.text.trim(),
      country: _selectedCountry,
    );

    try {
      await ref.read(profileProvider.notifier).updateProfile(req);
      if (mounted) {
        setState(() {
          _saving = false;
          _hasChanges = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.profileUpdated),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.updateProfileFailed),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);

    return profileAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        appBar: AppBar(leading: const ProfileBackButton()),
        body: Center(child: Text('${context.l10n.failedLoadProfile}: $e')),
      ),
      data: (profile) {
        if (profile == null) {
          return Scaffold(
            appBar: AppBar(leading: const ProfileBackButton()),
            body: Center(child: Text(context.l10n.couldNotLoadProfile)),
          );
        }
        _initFromProfile(profile);
        if (!_initialized) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.white,
          appBar: AppBar(
            backgroundColor: AppColors.white,
            elevation: 0,
            scrolledUnderElevation: 3,
            shadowColor: const Color(0x1A0F172A),
            leading: const ProfileBackButton(),
            title: Text(
              context.l10n.personalInformation,
              style: AppTextStyles.headingSM.copyWith(
                color: AppColors.slate900,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.pagePadding,
                    vertical: 20.h,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const AuthFieldLabel(label: 'First Name'),
                                  SizedBox(height: 6.h),
                                  AuthTextField(
                                    controller: _firstNameCtrl,
                                    hint: 'First name',
                                    validator: (v) =>
                                        v == null || v.trim().isEmpty
                                        ? 'Required'
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const AuthFieldLabel(label: 'Last Name'),
                                  SizedBox(height: 6.h),
                                  AuthTextField(
                                    controller: _lastNameCtrl,
                                    hint: 'Last name',
                                    validator: (v) =>
                                        v == null || v.trim().isEmpty
                                        ? 'Required'
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 18.h),
                        const AuthFieldLabel(label: 'Phone Number'),
                        SizedBox(height: 6.h),
                        AuthTextField(
                          controller: _phoneCtrl,
                          hint: '+33 6 12 34 56 78',
                          keyboardType: TextInputType.phone,
                        ),
                        SizedBox(height: 18.h),
                        const AuthFieldLabel(label: 'Email Address'),
                        SizedBox(height: 6.h),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: 18.w,
                            vertical: 14.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.slate100,
                            borderRadius: BorderRadius.circular(AppRadius.xl),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _emailCtrl.text,
                                  style: AppTextStyles.bodyMD.copyWith(
                                    color: AppColors.slate500,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.lock_outline_rounded,
                                size: 15.sp,
                                color: AppColors.slate400,
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(top: 4.h, left: 4.w),
                          child: Text(
                            'Email cannot be changed.',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.slate400,
                            ),
                          ),
                        ),
                        SizedBox(height: 18.h),
                        AuthFieldLabel(label: context.l10n.streetAddress),
                        SizedBox(height: 6.h),
                        AuthTextField(
                          controller: _streetCtrl,
                          hint: 'Street, building, apartment...',
                        ),
                        SizedBox(height: 18.h),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 110.w,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AuthFieldLabel(label: context.l10n.postalCode),
                                  SizedBox(height: 6.h),
                                  AuthTextField(
                                    controller: _postalCtrl,
                                    hint: '75001',
                                    keyboardType: TextInputType.number,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AuthFieldLabel(label: context.l10n.city),
                                  SizedBox(height: 6.h),
                                  AuthTextField(
                                    controller: _cityCtrl,
                                    hint: 'City',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 18.h),
                        const AuthFieldLabel(label: 'Country'),
                        SizedBox(height: 6.h),
                        CountryDropdown(
                          value: _selectedCountry,
                          onChanged: (v) {
                            if (v != null) {
                              setState(() {
                                _selectedCountry = v;
                                _hasChanges = true;
                              });
                            }
                          },
                        ),
                        SizedBox(height: 24.h),
                        const _InfoBanner(
                          text:
                              'Your personal information is used to improve your shipping experience.',
                        ),
                        SizedBox(height: 80.h),
                      ],
                    ),
                  ),
                ),
              ),
              _saving
                  ? Container(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.pagePadding,
                        12.h,
                        AppSpacing.pagePadding,
                        12.h + MediaQuery.of(context).padding.bottom,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        border: Border(
                          top: BorderSide(color: AppColors.slate100),
                        ),
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: AppSizes.buttonHeightLG,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppRadius.full),
                            ),
                          ),
                          onPressed: null,
                          child: SizedBox(
                            width: 22.w,
                            height: 22.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                    )
                  : SaveBar(hasChanges: _hasChanges, onSave: () => _onSave()),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared widgets — imported by address_book, language, partner pages
// ─────────────────────────────────────────────────────────────────────────────

class ProfileBackButton extends StatelessWidget {
  const ProfileBackButton({super.key});
  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => context.pop(),
      icon: Container(
        width: 34.w,
        height: 34.w,
        decoration: BoxDecoration(
          color: AppColors.slate100,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.arrow_back_rounded,
          size: 17.sp,
          color: AppColors.slate700,
        ),
      ),
    );
  }
}

class SaveBar extends StatelessWidget {
  const SaveBar({super.key, required this.hasChanges, required this.onSave});
  final bool hasChanges;
  final VoidCallback onSave;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        12.h,
        AppSpacing.pagePadding,
        12.h + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.slate100)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: AppSizes.buttonHeightLG,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: hasChanges
                ? AppColors.primary
                : AppColors.slate200,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
          onPressed: hasChanges ? onSave : null,
          child: Text(
            'Save Changes',
            style: AppTextStyles.buttonLG.copyWith(
              color: hasChanges ? AppColors.white : AppColors.slate400,
            ),
          ),
        ),
      ),
    );
  }
}

class CountryDropdown extends StatelessWidget {
  const CountryDropdown({
    super.key,
    required this.value,
    required this.onChanged,
  });
  final String value;
  final ValueChanged<String?> onChanged;
  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: kProfileCountries.contains(value) ? value : null,
      onChanged: onChanged,
      isExpanded: true,
      icon: Icon(
        Icons.keyboard_arrow_down_rounded,
        color: AppColors.slate400,
        size: 22.sp,
      ),
      style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate900),
      hint: Text(
        context.l10n.selectCountry,
        style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate400),
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.slate100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
      ),
      borderRadius: BorderRadius.circular(AppRadius.xl),
      dropdownColor: AppColors.white,
      items: kProfileCountries
          .map(
            (c) => DropdownMenuItem(
              value: c,
              child: Text(
                c,
                style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate900),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.slate50,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.slate100),
      ),
      child: Text(
        text,
        style: AppTextStyles.bodySM.copyWith(
          color: AppColors.slate500,
          height: 1.55,
        ),
      ),
    );
  }
}
