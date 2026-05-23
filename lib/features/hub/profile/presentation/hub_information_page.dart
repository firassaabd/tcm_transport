import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/theme/app_button_styles.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../../shared/widgets/auth_form_widgets.dart';
import '../../data/hub_session_provider.dart';
import '../../data/models/hub_model.dart';
import '../../data/models/hub_update_request.dart';
import '../application/hub_information_controller.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Local day schedule state
// ─────────────────────────────────────────────────────────────────────────────

class _DaySchedule {
  _DaySchedule({
    required this.isOpen,
    required this.openTime,
    required this.closeTime,
  });
  bool isOpen;
  TimeOfDay openTime;
  TimeOfDay closeTime;
}

const _kDayLabels = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday',
  'Friday', 'Saturday', 'Sunday',
];

const _kDayKeys = [
  'MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY',
  'FRIDAY', 'SATURDAY', 'SUNDAY',
];

// ─────────────────────────────────────────────────────────────────────────────
// Page
// ─────────────────────────────────────────────────────────────────────────────

class HubInformationPage extends ConsumerStatefulWidget {
  const HubInformationPage({super.key});

  @override
  ConsumerState<HubInformationPage> createState() => _HubInformationPageState();
}

class _HubInformationPageState extends ConsumerState<HubInformationPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _countryCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _volumeCtrl = TextEditingController();

  late List<_DaySchedule> _schedule;
  bool _initialized = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _countryCtrl.dispose();
    _cityCtrl.dispose();
    _addressCtrl.dispose();
    _weightCtrl.dispose();
    _volumeCtrl.dispose();
    super.dispose();
  }

  void _initFromHub(HubModel hub) {
    if (_initialized) return;
    _initialized = true;

    _nameCtrl.text = hub.name;
    _countryCtrl.text = hub.country;
    _cityCtrl.text = hub.city;
    _addressCtrl.text = hub.address;
    _weightCtrl.text = hub.maxParcelWeightKg.toInt().toString();
    _volumeCtrl.text = hub.maxParcelVolumeM3.toString();

    _schedule = List.generate(7, (i) {
      final dayKey = _kDayKeys[i];
      final apiDay =
          hub.openingHours.where((h) => h.day == dayKey).firstOrNull;

      if (apiDay == null || apiDay.isClosed) {
        return _DaySchedule(
          isOpen: false,
          openTime: const TimeOfDay(hour: 8, minute: 0),
          closeTime: const TimeOfDay(hour: 18, minute: 0),
        );
      }
      return _DaySchedule(
        isOpen: true,
        openTime: _parseTime(apiDay.openTime),
        closeTime: _parseTime(apiDay.closeTime),
      );
    });
  }

  TimeOfDay _parseTime(String hhmm) {
    final parts = hhmm.split(':');
    return TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 8,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );
  }

  String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _pickTime(int i, bool isOpenPicker) async {
    final current =
        isOpenPicker ? _schedule[i].openTime : _schedule[i].closeTime;
    final picked = await showTimePicker(
      context: context,
      initialTime: current,
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked == null) return;
    setState(() {
      if (isOpenPicker) {
        _schedule[i].openTime = picked;
      } else {
        _schedule[i].closeTime = picked;
      }
    });
  }

  String? _validateSchedule() {
    for (int i = 0; i < _schedule.length; i++) {
      final d = _schedule[i];
      if (!d.isOpen) continue;
      final openMins = d.openTime.hour * 60 + d.openTime.minute;
      final closeMins = d.closeTime.hour * 60 + d.closeTime.minute;
      if (closeMins <= openMins) {
        return '${_kDayLabels[i]}: closing time must be after opening time.';
      }
    }
    return null;
  }

  Future<void> _onSave() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final schedErr = _validateSchedule();
    if (schedErr != null) {
      _showSnack(schedErr, isError: true);
      return;
    }

    final hub = ref.read(hubSessionProvider).value?.first;
    if (hub == null) return;

    final hours = List.generate(7, (i) {
      final d = _schedule[i];
      return UpdateOpeningHourRequest(
        day: _kDayKeys[i],
        isOpen: d.isOpen,
        openTime: d.isOpen ? _fmt(d.openTime) : '00:00',
        closeTime: d.isOpen ? _fmt(d.closeTime) : '00:00',
      );
    });

    final request = UpdateHubRequest(
      name: _nameCtrl.text.trim(),
      country: _countryCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      maxParcelWeightKg: int.tryParse(_weightCtrl.text.trim()) ?? 0,
      maxParcelVolumeM3: double.tryParse(_volumeCtrl.text.trim()) ?? 0,
      openingHours: hours,
    );

    final ok = await ref
        .read(hubInformationControllerProvider.notifier)
        .updateHub(hub.id, request);

    if (!mounted) return;
    if (ok) {
      _showSnack('Hub information updated successfully.', isError: false);
      Navigator.of(context).pop();
    }
  }

  void _showSnack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hub = ref.watch(hubSessionProvider).value?.first;
    if (hub != null) _initFromHub(hub);

    final ctrlState = ref.watch(hubInformationControllerProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 3,
        shadowColor: const Color(0x1A0F172A),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              size: 18.sp, color: AppColors.slate700),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Hub Information',
          style: AppTextStyles.headingSM.copyWith(
            color: AppColors.slate900,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: hub == null
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.pagePadding,
                  20.h,
                  AppSpacing.pagePadding,
                  32.h,
                ),
                children: [
                  // ── Hub info ───────────────────────────────
                  _SectionCard(
                    children: [
                      _Field(
                        label: 'Hub Name',
                        child: AuthTextField(
                          controller: _nameCtrl,
                          hint: 'e.g. Marseille Central Depot',
                          textCapitalization: TextCapitalization.words,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _Field(
                              label: 'Country',
                              child: AuthTextField(
                                controller: _countryCtrl,
                                hint: 'France',
                                textCapitalization: TextCapitalization.words,
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                        ? 'Required'
                                        : null,
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: _Field(
                              label: 'City',
                              child: AuthTextField(
                                controller: _cityCtrl,
                                hint: 'Marseille',
                                textCapitalization: TextCapitalization.words,
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                        ? 'Required'
                                        : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),
                      _Field(
                        label: 'Address',
                        child: TextFormField(
                          controller: _addressCtrl,
                          maxLines: 2,
                          textCapitalization: TextCapitalization.sentences,
                          style: AppTextStyles.bodyMD
                              .copyWith(color: AppColors.slate900),
                          decoration: authInputDecoration(
                            hint: 'Enter full depot address',
                          ).copyWith(
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 18.w, vertical: 14.h),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _Field(
                              label: 'Max Weight (kg)',
                              child: AuthTextField(
                                controller: _weightCtrl,
                                hint: '300',
                                keyboardType: TextInputType.number,
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return 'Required';
                                  }
                                  if (int.tryParse(v.trim()) == null) {
                                    return 'Whole number';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: _Field(
                              label: 'Max Volume (m³)',
                              child: AuthTextField(
                                controller: _volumeCtrl,
                                hint: '40',
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return 'Required';
                                  }
                                  if (double.tryParse(v.trim()) == null) {
                                    return 'Invalid number';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  SizedBox(height: 20.h),

                  // ── Opening hours ──────────────────────────
                  Row(
                    children: [
                      Icon(Icons.schedule_rounded,
                          size: 18.sp, color: AppColors.slate700),
                      SizedBox(width: 8.w),
                      Text(
                        'Opening Hours',
                        style: AppTextStyles.headingSM.copyWith(
                          color: AppColors.slate900,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 12.h),

                  _SectionCard(
                    children: List.generate(7, (i) {
                      final d = _schedule[i];
                      return Column(
                        children: [
                          if (i > 0)
                            Divider(height: 1, color: AppColors.slate100),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 14.h),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        _kDayLabels[i],
                                        style: AppTextStyles.labelLG.copyWith(
                                          color: AppColors.slate800,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      'Open',
                                      style: AppTextStyles.bodySM.copyWith(
                                        color: d.isOpen
                                            ? AppColors.slate700
                                            : AppColors.slate400,
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    Switch(
                                      value: d.isOpen,
                                      activeColor: AppColors.primary,
                                      onChanged: (v) =>
                                          setState(() => d.isOpen = v),
                                    ),
                                  ],
                                ),
                                if (d.isOpen) ...[
                                  SizedBox(height: 10.h),
                                  Row(
                                    children: [
                                      _TimeChip(
                                        label: 'Opening',
                                        time: _fmt(d.openTime),
                                        onTap: () => _pickTime(i, true),
                                      ),
                                      SizedBox(width: 10.w),
                                      _TimeChip(
                                        label: 'Closing',
                                        time: _fmt(d.closeTime),
                                        onTap: () => _pickTime(i, false),
                                      ),
                                    ],
                                  ),
                                ] else
                                  Padding(
                                    padding: EdgeInsets.only(top: 4.h),
                                    child: Text(
                                      'Closed',
                                      style: AppTextStyles.bodySM.copyWith(
                                        color: AppColors.slate400,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }),
                  ),

                  if (ctrlState.errorMessage != null) ...[
                    SizedBox(height: 16.h),
                    Container(
                      padding: EdgeInsets.all(14.w),
                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                            color: AppColors.error.withOpacity(0.25)),
                      ),
                      child: Text(
                        ctrlState.errorMessage!,
                        style:
                            AppTextStyles.bodySM.copyWith(color: AppColors.error),
                      ),
                    ),
                  ],

                  SizedBox(height: 28.h),

                  SizedBox(
                    width: double.infinity,
                    height: AppSizes.buttonHeightLG,
                    child: ElevatedButton(
                      onPressed: ctrlState.isLoading ? null : _onSave,
                      style: AppButtonStyles.primary,
                      child: ctrlState.isLoading
                          ? SizedBox(
                              width: 22.w,
                              height: 22.w,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.white,
                              ),
                            )
                          : Text(
                              'Save Changes',
                              style: AppTextStyles.buttonLG
                                  .copyWith(color: AppColors.white),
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
// Shared local widgets
// ─────────────────────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.slate100),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowSm,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthFieldLabel(label: label),
        SizedBox(height: 6.h),
        child,
      ],
    );
  }
}

class _TimeChip extends StatelessWidget {
  const _TimeChip({
    required this.label,
    required this.time,
    required this.onTap,
  });
  final String label;
  final String time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTextStyles.caption.copyWith(color: AppColors.slate400),
            ),
            SizedBox(height: 4.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: AppColors.slate50,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.slate200),
              ),
              child: Text(
                time,
                style: AppTextStyles.labelMD.copyWith(
                  color: AppColors.slate800,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
