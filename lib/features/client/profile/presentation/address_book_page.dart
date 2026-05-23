import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/features/client/profile/application/profile_controller.dart';
import 'package:tcm_transport/features/client/profile/data/models/profile_model.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';
import 'package:tcm_transport/shared/theme/app_text_styles.dart';
import 'package:tcm_transport/shared/widgets/auth_form_widgets.dart';

import 'personal_information_page.dart' show ProfileBackButton, CountryDropdown;
import '../../../../core/l10n/l10n_extension.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Address Book Page — shared by CLIENT and TRANSPORTEUR
// ─────────────────────────────────────────────────────────────────────────────

class AddressBookPage extends ConsumerWidget {
  const AddressBookPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 3,
        shadowColor: const Color(0x1A0F172A),
        leading: const ProfileBackButton(),
        title: Text(
          context.l10n.addressBook,
          style: AppTextStyles.headingSM.copyWith(
            color: AppColors.slate900,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('${context.l10n.failedLoadData}: $e')),
        data: (profile) {
          final addresses = profile?.user.addresses ?? [];
          return Column(
            children: [
              _InfoBanner(),
              Divider(height: 1, color: AppColors.slate100),
              Expanded(
                child: addresses.isEmpty
                    ? _EmptyState()
                    : ListView.separated(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.pagePadding,
                          vertical: 16.h,
                        ),
                        itemCount: addresses.length,
                        separatorBuilder: (_, _) => SizedBox(height: 12.h),
                        itemBuilder: (_, i) {
                          final addr = addresses[i];
                          return _AddressCard(
                            address: addr,
                            onEdit: () => _showSheet(
                              context,
                              ref,
                              existing: addr,
                            ),
                            onDelete: () => _confirmDelete(context, ref, addr),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showSheet(context, ref),
        backgroundColor: AppColors.primary,
        child: Icon(Icons.add_rounded, color: AppColors.white, size: 26.sp),
      ),
    );
  }

  void _showSheet(BuildContext context, WidgetRef ref, {UserAddress? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddressSheet(
        existing: existing,
        onSave: (req) async {
          if (existing != null) {
            await ref
                .read(profileProvider.notifier)
                .updateAddress(existing.id, req);
          } else {
            await ref.read(profileProvider.notifier).addAddress(req);
          }
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, UserAddress addr) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: Text(context.l10n.deleteAddressTitle, style: AppTextStyles.headingSM),
        content: Text(
          'Remove "${addr.displayLabel}" from your address book?',
          style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate500),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancelAction),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(profileProvider.notifier).deleteAddress(addr.id);
            },
            child: Text(context.l10n.deleteAction, style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Info banner
// ─────────────────────────────────────────────────────────────────────────────

class _InfoBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        12.h,
        AppSpacing.pagePadding,
        14.h,
      ),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: AppColors.primary50,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.primary100),
        ),
        child: Row(
          children: [
            Icon(
              Icons.info_outline_rounded,
              size: 16.sp,
              color: AppColors.primary,
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                'These are YOUR pickup addresses. Select one when booking to auto-fill where we collect your parcel.',
                style: AppTextStyles.bodySM.copyWith(
                  color: AppColors.primary700,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Empty state
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.location_off_outlined, size: 48.sp, color: AppColors.slate300),
          SizedBox(height: 12.h),
          Text(
            context.l10n.noAddresses,
            style: AppTextStyles.headingSM.copyWith(color: AppColors.slate500),
          ),
          SizedBox(height: 4.h),
          Text(
            'Tap + to add your first address.',
            style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate400),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Address card
// ─────────────────────────────────────────────────────────────────────────────

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.address,
    required this.onEdit,
    required this.onDelete,
  });

  final UserAddress address;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  IconData get _icon => switch (address.label.toLowerCase()) {
    'home' => Icons.home_outlined,
    'office' => Icons.business_outlined,
    'warehouse' => Icons.warehouse_outlined,
    _ => Icons.location_on_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: address.isDefault ? AppColors.primary : AppColors.slate100,
          width: address.isDefault ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowSm,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Icon ─────────────────────────────────
          Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: address.isDefault
                  ? AppColors.primary100
                  : AppColors.slate100,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              _icon,
              size: 18.sp,
              color: address.isDefault ? AppColors.primary : AppColors.slate500,
            ),
          ),

          SizedBox(width: 12.w),

          // ── Text ─────────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      address.displayLabel,
                      style: AppTextStyles.labelLG.copyWith(
                        color: AppColors.slate900,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (address.isDefault) ...[
                      SizedBox(width: 8.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 7.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          'Default',
                          style: AppTextStyles.labelSM.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  address.address,
                  style: AppTextStyles.bodyMD.copyWith(
                    color: AppColors.slate700,
                  ),
                ),
                Text(
                  '${address.city}, ${address.country}',
                  style: AppTextStyles.bodySM.copyWith(
                    color: AppColors.slate400,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: 8.w),

          // ── Edit + Delete ─────────────────────────
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: onEdit,
                child: Container(
                  width: 32.w,
                  height: 32.w,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.edit_outlined,
                    size: 14.sp,
                    color: AppColors.primary,
                  ),
                ),
              ),
              SizedBox(height: 8.h),
              GestureDetector(
                onTap: onDelete,
                child: Container(
                  width: 32.w,
                  height: 32.w,
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    size: 14.sp,
                    color: AppColors.error,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Add / Edit sheet
// ─────────────────────────────────────────────────────────────────────────────

const _kLabelSuggestions = ['Home', 'Office', 'Warehouse', 'Other'];

class _AddressSheet extends StatefulWidget {
  const _AddressSheet({this.existing, required this.onSave});

  final UserAddress? existing;
  final Future<void> Function(AddressRequest) onSave;

  @override
  State<_AddressSheet> createState() => _AddressSheetState();
}

class _AddressSheetState extends State<_AddressSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _labelCtrl;
  late final TextEditingController _streetCtrl;
  late final TextEditingController _postalCtrl;
  late final TextEditingController _cityCtrl;
  late String _country;
  late bool _isDefault;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _labelCtrl = TextEditingController(text: e?.displayLabel ?? '');
    _streetCtrl = TextEditingController(text: e?.address ?? '');
    _postalCtrl = TextEditingController(text: e?.postalCode ?? '');
    _cityCtrl = TextEditingController(text: e?.city ?? '');
    _country = e?.country ?? 'France';
    _isDefault = e?.isDefault ?? false;
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _streetCtrl.dispose();
    _postalCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      await widget.onSave(
        AddressRequest(
          label: _labelCtrl.text.trim(),
          address: _streetCtrl.text.trim(),
          postalCode: _postalCtrl.text.trim().isEmpty
              ? null
              : _postalCtrl.text.trim(),
          city: _cityCtrl.text.trim(),
          country: _country,
          isDefault: _isDefault,
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.failedSaveAddress)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.pagePadding,
          0,
          AppSpacing.pagePadding,
          24.h,
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Handle ──────────────────────────
                Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    child: Container(
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: AppColors.slate200,
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                  ),
                ),

                Text(
                  isEdit ? context.l10n.editAddress : context.l10n.addAddress,
                  style: AppTextStyles.headingSM.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 20.h),

                // ── Label chips ──────────────────────
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: _kLabelSuggestions.map((s) {
                    final selected = _labelCtrl.text.toLowerCase() == s.toLowerCase();
                    return GestureDetector(
                      onTap: () => setState(() => _labelCtrl.text = s),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 7.h,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primary : AppColors.slate100,
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(
                            color: selected
                                ? AppColors.primary
                                : AppColors.slate200,
                          ),
                        ),
                        child: Text(
                          s,
                          style: AppTextStyles.labelMD.copyWith(
                            color: selected
                                ? AppColors.white
                                : AppColors.slate600,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                SizedBox(height: 16.h),

                // ── Label field ──────────────────────
                const AuthFieldLabel(label: 'Label'),
                SizedBox(height: 6.h),
                AuthTextField(
                  controller: _labelCtrl,
                  hint: 'e.g. Home, Office, Warehouse',
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Label is required' : null,
                ),
                SizedBox(height: 14.h),

                // ── Street ───────────────────────────
                AuthFieldLabel(label: context.l10n.streetAddress),
                SizedBox(height: 6.h),
                AuthTextField(
                  controller: _streetCtrl,
                  hint: 'Street, building, apartment...',
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Address is required' : null,
                ),
                SizedBox(height: 14.h),

                // ── Postal + City ────────────────────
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
                SizedBox(height: 14.h),

                // ── Country ──────────────────────────
                const AuthFieldLabel(label: 'Country'),
                SizedBox(height: 6.h),
                CountryDropdown(
                  value: _country,
                  onChanged: (v) {
                    if (v != null) setState(() => _country = v);
                  },
                ),
                SizedBox(height: 14.h),

                // ── Default toggle ───────────────────
                GestureDetector(
                  onTap: () => setState(() => _isDefault = !_isDefault),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 22.w,
                        height: 22.w,
                        decoration: BoxDecoration(
                          color: _isDefault
                              ? AppColors.primary
                              : AppColors.white,
                          borderRadius: BorderRadius.circular(6.r),
                          border: Border.all(
                            color: _isDefault
                                ? AppColors.primary
                                : AppColors.slate300,
                            width: 1.5,
                          ),
                        ),
                        child: _isDefault
                            ? Icon(
                                Icons.check_rounded,
                                size: 14.sp,
                                color: AppColors.white,
                              )
                            : null,
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        'Set as default address',
                        style: AppTextStyles.bodyMD.copyWith(
                          color: AppColors.slate700,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),

                // ── Save button ──────────────────────
                SizedBox(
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
                    onPressed: _saving ? null : _submit,
                    child: _saving
                        ? SizedBox(
                            width: 20.w,
                            height: 20.w,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          )
                        : Text(
                            isEdit ? context.l10n.editAddress : context.l10n.saveAddress,
                            style: AppTextStyles.buttonLG.copyWith(
                              color: AppColors.white,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
