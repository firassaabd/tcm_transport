import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/theme/app_button_styles.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../../shared/widgets/auth_form_widgets.dart';
import '../../../auth/application/auth_controller.dart';
import '../../data/hub_session_provider.dart';
import '../../data/models/hub_create_request.dart';
import '../application/hub_details_controller.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Local state for one day's schedule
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
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

// ─────────────────────────────────────────────────────────────────────────────
// Page
// ─────────────────────────────────────────────────────────────────────────────

class HubDetailsPage extends ConsumerStatefulWidget {
  const HubDetailsPage({super.key});

  @override
  ConsumerState<HubDetailsPage> createState() => _HubDetailsPageState();
}

class _HubDetailsPageState extends ConsumerState<HubDetailsPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _countryCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _volumeCtrl = TextEditingController();

  bool _checking = true;

  // Default schedule: Mon–Fri open 08:00–18:00, Sat–Sun closed
  late final List<_DaySchedule> _schedule = List.generate(7, (i) {
    final weekday = i < 5;
    return _DaySchedule(
      isOpen: weekday,
      openTime: const TimeOfDay(hour: 8, minute: 0),
      closeTime: const TimeOfDay(hour: 18, minute: 0),
    );
  });

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkHubExists());
  }

  Future<void> _checkHubExists() async {
    try {
      final session = await ref.read(hubSessionProvider.future);
      if (!mounted) return;
      if (session.count > 0) {
        context.go(AppRoutes.hubDashboard);
        return;
      }
    } catch (_) {
      // If the fetch fails, fall through and show the form.
    }
    if (mounted) setState(() => _checking = false);
  }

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

  // ── Helpers ────────────────────────────────────────

  String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _pickTime(int dayIndex, bool isOpen) async {
    final current =
        isOpen ? _schedule[dayIndex].openTime : _schedule[dayIndex].closeTime;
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
      if (isOpen) {
        _schedule[dayIndex].openTime = picked;
      } else {
        _schedule[dayIndex].closeTime = picked;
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

  Future<void> _onSubmit() async {
    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) return;

    final scheduleError = _validateSchedule();
    if (scheduleError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(scheduleError),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
      );
      return;
    }

    final managerId = await ref.read(currentUserIdProvider.future);
    if (!mounted) return;

    if (managerId == null || managerId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Session expired. Please sign in again.'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
      );
      return;
    }

    final hours = List.generate(_schedule.length, (i) {
      final d = _schedule[i];
      return OpeningHoursRequest(
        day: kHubApiDays[i],
        isOpen: d.isOpen,
        openTime: d.isOpen ? _fmt(d.openTime) : null,
        closeTime: d.isOpen ? _fmt(d.closeTime) : null,
      );
    });

    final request = CreateHubRequest(
      name: _nameCtrl.text.trim(),
      country: _countryCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      maxParcelWeightKg: int.parse(_weightCtrl.text.trim()),
      maxParcelVolumeM3: double.parse(_volumeCtrl.text.trim()),
      managerId: managerId,
      openingHours: hours,
    );

    final ok =
        await ref.read(hubDetailsControllerProvider.notifier).createHub(request);
    if (!mounted) return;

    if (ok) {
      context.go(AppRoutes.hubDashboard);
    }
  }

  // ── Build ──────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        backgroundColor: AppColors.slate50,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final state = ref.watch(hubDetailsControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.slate50,
      body: SafeArea(
        child: Column(
          children: [
            // ── App bar ──────────────────────────────────
            _TopBar(),

            // ── Scrollable form ──────────────────────────
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.pagePadding,
                    16.h,
                    AppSpacing.pagePadding,
                    32.h,
                  ),
                  children: [
                    // Title / subtitle
                    Text(
                      'Hub Information',
                      style: AppTextStyles.headingMD.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.slate900,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Configure your depot details and operating schedule.',
                      style: AppTextStyles.bodyMD
                          .copyWith(color: AppColors.slate500),
                    ),

                    SizedBox(height: 24.h),

                    // ── Hub info card ──────────────────────
                    _SectionCard(
                      children: [
                        _Field(
                          label: 'Hub Name',
                          child: AuthTextField(
                            controller: _nameCtrl,
                            hint: 'e.g. Paris Central Hub',
                            textCapitalization: TextCapitalization.words,
                            validator: (v) =>
                                (v == null || v.trim().isEmpty)
                                    ? 'Hub name is required'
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
                                  hint: 'e.g. France',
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
                                  hint: 'e.g. Paris',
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
                              hint: 'e.g. 12 Rue de la Logistique',
                            ).copyWith(
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 18.w,
                                vertical: 14.h,
                              ),
                            ),
                            validator: (v) =>
                                (v == null || v.trim().isEmpty)
                                    ? 'Address is required'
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
                                  hint: 'e.g. 10000',
                                  keyboardType: TextInputType.number,
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return 'Required';
                                    }
                                    if (int.tryParse(v.trim()) == null) {
                                      return 'Must be a whole number';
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
                                  hint: 'e.g. 120',
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return 'Required';
                                    }
                                    if (double.tryParse(v.trim()) == null) {
                                      return 'Must be a number';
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

                    // ── Opening hours card ─────────────────
                    Text(
                      'Opening Hours',
                      style: AppTextStyles.headingSM.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.slate900,
                      ),
                    ),
                    SizedBox(height: 12.h),

                    _SectionCard(
                      children: List.generate(
                        _schedule.length,
                        (i) => _DayRow(
                          label: _kDayLabels[i],
                          schedule: _schedule[i],
                          isLast: i == _schedule.length - 1,
                          onToggle: (v) =>
                              setState(() => _schedule[i].isOpen = v),
                          onTapOpen: () => _pickTime(i, true),
                          onTapClose: () => _pickTime(i, false),
                          formatTime: _fmt,
                        ),
                      ),
                    ),

                    SizedBox(height: 24.h),

                    // ── Error banner ───────────────────────
                    if (state.errorMessage != null) ...[
                      _ErrorBanner(message: state.errorMessage!),
                      SizedBox(height: 16.h),
                    ],

                    // ── Submit button ──────────────────────
                    SizedBox(
                      width: double.infinity,
                      height: AppSizes.buttonHeightLG,
                      child: ElevatedButton(
                        style: state.isLoading
                            ? AppButtonStyles.disabled
                            : AppButtonStyles.primary,
                        onPressed: state.isLoading ? null : _onSubmit,
                        child: state.isLoading
                            ? SizedBox(
                                width: 22.w,
                                height: 22.w,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppColors.white,
                                ),
                              )
                            : Text(
                                'Create Hub',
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
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Top bar
// ─────────────────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 18.sp,
              color: AppColors.slate800,
            ),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          SizedBox(width: 4.w),
          Text(
            'Hub Setup',
            style: AppTextStyles.headingSM.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.slate900,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reusable card wrapper
// ─────────────────────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: AppColors.slate200.withOpacity(0.6),
            blurRadius: 12,
            offset: const Offset(0, 3),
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

// ─────────────────────────────────────────────────────────────────────────────
// Field with label
// ─────────────────────────────────────────────────────────────────────────────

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

// ─────────────────────────────────────────────────────────────────────────────
// Day row in the opening hours section
// ─────────────────────────────────────────────────────────────────────────────

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.label,
    required this.schedule,
    required this.isLast,
    required this.onToggle,
    required this.onTapOpen,
    required this.onTapClose,
    required this.formatTime,
  });

  final String label;
  final _DaySchedule schedule;
  final bool isLast;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTapOpen;
  final VoidCallback onTapClose;
  final String Function(TimeOfDay) formatTime;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          child: Row(
            children: [
              // Day name
              SizedBox(
                width: 90.w,
                child: Text(
                  label,
                  style: AppTextStyles.labelMD.copyWith(
                    color: AppColors.slate800,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              // Toggle
              Transform.scale(
                scale: 0.85,
                child: Switch(
                  value: schedule.isOpen,
                  onChanged: onToggle,
                  activeColor: AppColors.primary,
                  trackColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return AppColors.primary100;
                    }
                    return AppColors.slate200;
                  }),
                ),
              ),

              SizedBox(width: 6.w),

              // Time slots or "Closed" label
              if (!schedule.isOpen)
                Text(
                  'Closed',
                  style: AppTextStyles.bodySM
                      .copyWith(color: AppColors.slate400),
                )
              else
                Expanded(
                  child: Row(
                    children: [
                      _TimeChip(
                        time: formatTime(schedule.openTime),
                        onTap: onTapOpen,
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6.w),
                        child: Text(
                          '–',
                          style: AppTextStyles.bodyMD
                              .copyWith(color: AppColors.slate400),
                        ),
                      ),
                      _TimeChip(
                        time: formatTime(schedule.closeTime),
                        onTap: onTapClose,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (!isLast) Divider(color: AppColors.slate100, height: 1),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tappable time chip
// ─────────────────────────────────────────────────────────────────────────────

class _TimeChip extends StatelessWidget {
  const _TimeChip({required this.time, required this.onTap});
  final String time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: AppColors.slate100,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.slate200),
        ),
        child: Text(
          time,
          style: AppTextStyles.labelSM.copyWith(
            color: AppColors.slate800,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Error banner
// ─────────────────────────────────────────────────────────────────────────────

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.error50,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.error100),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 16.sp,
            color: AppColors.error,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              message,
              style:
                  AppTextStyles.bodySM.copyWith(color: AppColors.error600),
            ),
          ),
        ],
      ),
    );
  }
}
