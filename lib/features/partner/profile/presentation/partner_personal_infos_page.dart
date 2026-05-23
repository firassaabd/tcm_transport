import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tcm_transport/features/client/profile/application/profile_controller.dart';
import 'package:tcm_transport/features/client/profile/data/models/profile_model.dart';
import 'package:tcm_transport/features/client/profile/presentation/personal_information_page.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../../shared/widgets/auth_form_widgets.dart';
import '../../../../core/l10n/l10n_extension.dart';

class PartnerPersonalInfoPage extends ConsumerStatefulWidget {
  const PartnerPersonalInfoPage({super.key});

  @override
  ConsumerState<PartnerPersonalInfoPage> createState() =>
      _PartnerPersonalInfoPageState();
}

class _PartnerPersonalInfoPageState
    extends ConsumerState<PartnerPersonalInfoPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _firstNameCtrl;
  late final TextEditingController _lastNameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _streetCtrl;
  late final TextEditingController _postalCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _companyCtrl;
  String _selectedCountry = 'France';

  bool _hasChanges = false;
  bool _initialized = false;
  bool _saving = false;

  void _initFromProfile(UserProfile profile) {
    if (_initialized) return;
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
    _companyCtrl = TextEditingController(
      text: profile.user.companyName ?? profile.companyName ?? '',
    );
    _selectedCountry = address?.country ?? 'France';

    for (final c in [
      _firstNameCtrl,
      _lastNameCtrl,
      _phoneCtrl,
      _emailCtrl,
      _streetCtrl,
      _postalCtrl,
      _cityCtrl,
      _companyCtrl,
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
        _companyCtrl,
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
      companyName: _companyCtrl.text.trim().isEmpty
          ? null
          : _companyCtrl.text.trim(),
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
        appBar: AppBar(leading: ProfileBackButton()),
        body: Center(child: Text('${context.l10n.failedLoadProfile}: $e')),
      ),
      data: (profile) {
        if (profile == null) {
          return Scaffold(
            appBar: AppBar(leading: ProfileBackButton()),
            body: Center(child: Text(context.l10n.couldNotLoadProfile)),
          );
        }
        _initFromProfile(profile);

        if (!_initialized) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final isCompany = (profile.user.companyName ?? '').isNotEmpty;

        return Scaffold(
          backgroundColor: AppColors.white,
          appBar: AppBar(
            backgroundColor: AppColors.white,
            elevation: 0,
            scrolledUnderElevation: 3,
            shadowColor: const Color(0x1A0F172A),
            leading: ProfileBackButton(),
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
                      // ── First + Last Name ──────────────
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

                      // ── Phone ──────────────────────────
                      const AuthFieldLabel(label: 'Phone Number'),
                      SizedBox(height: 6.h),
                      AuthTextField(
                        controller: _phoneCtrl,
                        hint: '+33 6 12 34 56 78',
                        keyboardType: TextInputType.phone,
                      ),

                      SizedBox(height: 18.h),

                      // ── Email ──────────────────────────
                      const AuthFieldLabel(label: 'Email Address'),
                      SizedBox(height: 6.h),
                      AuthTextField(
                        controller: _emailCtrl,
                        hint: 'Email address',
                        keyboardType: TextInputType.emailAddress,
                      ),

                      SizedBox(height: 18.h),

                      // ── Street Address ─────────────────
                      AuthFieldLabel(label: context.l10n.streetAddress),
                      SizedBox(height: 6.h),
                      AuthTextField(
                        controller: _streetCtrl,
                        hint: 'Street, building...',
                      ),

                      SizedBox(height: 18.h),

                      // ── Postal Code + City ─────────────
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
                                  hint: '20250',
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

                      // ── Country ────────────────────────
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

                      // ── Company (partner only) ─────────
                      if (isCompany) ...[
                        SizedBox(height: 18.h),
                        const AuthFieldLabel(label: 'Company Name'),
                        SizedBox(height: 6.h),
                        AuthTextField(
                          controller: _companyCtrl,
                          hint: 'Company name',
                        ),
                      ],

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
