import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/features/client/profile/application/recipient_controller.dart';
import 'package:tcm_transport/features/client/profile/data/models/recipient_models.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';
import 'package:tcm_transport/shared/theme/app_text_styles.dart';
import 'package:tcm_transport/shared/widgets/auth_form_widgets.dart';

import 'personal_information_page.dart'
    show ProfileBackButton, SaveBar, CountryDropdown;
import '../../../../core/l10n/l10n_extension.dart';

/// Handles both ADD (recipient == null) and EDIT (recipient != null) modes.
class AddReceiverPage extends ConsumerStatefulWidget {
  const AddReceiverPage({super.key, this.recipient});

  /// When non-null the page opens in edit mode, pre-filled with existing data.
  final Recipient? recipient;

  @override
  ConsumerState<AddReceiverPage> createState() => _AddReceiverPageState();
}

class _AddReceiverPageState extends ConsumerState<AddReceiverPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _firstNameCtrl;
  late final TextEditingController _lastNameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _postalCtrl;
  late final TextEditingController _cityCtrl;
  late String _selectedCountry;

  bool _hasChanges = false;
  bool _saving = false;

  bool get _isEdit => widget.recipient != null;

  @override
  void initState() {
    super.initState();
    final r = widget.recipient;
    _firstNameCtrl = TextEditingController(text: r?.firstName ?? '');
    _lastNameCtrl = TextEditingController(text: r?.lastName ?? '');
    _phoneCtrl = TextEditingController(text: r?.phone ?? '');
    _emailCtrl = TextEditingController(text: r?.email ?? '');
    _addressCtrl = TextEditingController(text: r?.address ?? '');
    _postalCtrl = TextEditingController(text: r?.postalCode ?? '');
    _cityCtrl = TextEditingController(text: r?.city ?? '');
    _selectedCountry = r?.country ?? 'France';

    for (final c in [
      _firstNameCtrl,
      _lastNameCtrl,
      _phoneCtrl,
      _emailCtrl,
      _addressCtrl,
      _postalCtrl,
      _cityCtrl,
    ]) {
      c.addListener(() => setState(() => _hasChanges = true));
    }
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _postalCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  Future<void> _onSave() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);

    final req = RecipientRequest(
      firstName: _firstNameCtrl.text.trim(),
      lastName: _lastNameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      postalCode: _postalCtrl.text.trim().isEmpty
          ? null
          : _postalCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      country: _selectedCountry,
    );

    try {
      if (_isEdit) {
        await ref
            .read(recipientsProvider.notifier)
            .edit(widget.recipient!.id, req);
      } else {
        await ref.read(recipientsProvider.notifier).add(req);
      }
      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEdit
                  ? 'Receiver updated successfully'
                  : 'Receiver saved successfully',
            ),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.failedSaveReceiver),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 3,
        shadowColor: const Color(0x1A0F172A),
        leading: const ProfileBackButton(),
        title: Text(
          _isEdit ? context.l10n.editReceiver : context.l10n.addReceiver,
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
                    // ── First + Last Name ────────────────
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
                                textCapitalization: TextCapitalization.words,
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
                                textCapitalization: TextCapitalization.words,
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

                    // ── Phone ────────────────────────────
                    const AuthFieldLabel(label: 'Phone Number'),
                    SizedBox(height: 6.h),
                    AuthTextField(
                      controller: _phoneCtrl,
                      hint: '+212 6 12 34 56 78',
                      keyboardType: TextInputType.phone,
                      validator: (v) =>
                          v == null || v.trim().isEmpty
                          ? 'Phone is required'
                          : null,
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 4.h, left: 4.w),
                      child: Text(
                        'Include country code (+212, +33…)',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.slate400,
                        ),
                      ),
                    ),

                    SizedBox(height: 18.h),

                    // ── Email (optional) ─────────────────
                    const AuthFieldLabel(label: 'Email Address (Optional)'),
                    SizedBox(height: 6.h),
                    AuthTextField(
                      controller: _emailCtrl,
                      hint: 'receiver@example.com',
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return null;
                        if (!v.contains('@')) return 'Enter a valid email';
                        return null;
                      },
                    ),

                    SizedBox(height: 18.h),

                    // ── Street Address ───────────────────
                    AuthFieldLabel(label: context.l10n.streetAddress),
                    SizedBox(height: 6.h),
                    TextFormField(
                      controller: _addressCtrl,
                      maxLines: 2,
                      style: AppTextStyles.bodyMD.copyWith(
                        color: AppColors.slate900,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Street, building, apartment…',
                        hintStyle: AppTextStyles.bodyMD.copyWith(
                          color: AppColors.slate400,
                        ),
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
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 1.5,
                          ),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 18.w,
                          vertical: 14.h,
                        ),
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty
                          ? 'Address is required'
                          : null,
                    ),

                    SizedBox(height: 18.h),

                    // ── Postal Code + City ───────────────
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
                                hint: '1000',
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

                    // ── Country ──────────────────────────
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

                    SizedBox(height: 20.h),

                    _SaveTimeBanner(),

                    SizedBox(height: 80.h),
                  ],
                ),
              ),
            ),
          ),

          // ── Sticky save bar ──────────────────────────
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
                    border: Border(top: BorderSide(color: AppColors.slate100)),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: AppSizes.buttonHeightLG,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                      ),
                      onPressed: null,
                      child: SizedBox(
                        width: 22.w,
                        height: 22.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),
                )
              : SaveBar(hasChanges: _isEdit || _hasChanges, onSave: _onSave),
        ],
      ),
    );
  }
}

class _SaveTimeBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.primary50,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.primary100),
      ),
      child: RichText(
        text: TextSpan(
          style: AppTextStyles.bodySM.copyWith(
            color: AppColors.primary700,
            height: 1.55,
          ),
          children: [
            TextSpan(
              text: 'Save time on future bookings. ',
              style: AppTextStyles.bodySM.copyWith(
                color: AppColors.primary700,
                fontWeight: FontWeight.w700,
              ),
            ),
            const TextSpan(
              text:
                  'Add receivers you frequently send packages to '
                  'and quickly select them when booking.',
            ),
          ],
        ),
      ),
    );
  }
}
