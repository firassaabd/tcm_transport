import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tcm_transport/features/client/profile/application/profile_controller.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';
import 'package:tcm_transport/shared/theme/app_text_styles.dart';

// ─────────────────────────────────────────────────────────────────────────────
// UploadableAvatar
//
// Shared widget used on both the client and partner profile pages.
// Shows the user's avatar (network image or initials fallback), and allows
// tapping to pick a new image from gallery and upload it.
// ─────────────────────────────────────────────────────────────────────────────

class UploadableAvatar extends ConsumerStatefulWidget {
  const UploadableAvatar({
    super.key,
    required this.initials,
    this.avatarUrl,
    this.size = 88,
  });

  final String initials;
  final String? avatarUrl;

  /// Diameter of the circle in logical pixels (before .w scaling).
  final double size;

  @override
  ConsumerState<UploadableAvatar> createState() => _UploadableAvatarState();
}

class _UploadableAvatarState extends ConsumerState<UploadableAvatar> {
  bool _uploading = false;

  Future<void> _pickAndUpload() async {
    if (_uploading) return;

    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1024,
      maxHeight: 1024,
    );

    if (file == null) return; // user cancelled

    // Basic size validation (~5 MB)
    final bytes = await file.length();
    if (bytes > 5 * 1024 * 1024) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Image must be smaller than 5 MB.')),
        );
      }
      return;
    }

    setState(() => _uploading = true);
    try {
      await ref.read(profileProvider.notifier).uploadAvatar(file);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size.w;
    final badgeSize = (size * 0.32).clamp(24.0, 32.0);

    return GestureDetector(
      onTap: _uploading ? null : _pickAndUpload,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // ── Avatar circle ───────────────────────────
          _AvatarCircle(
            size: size,
            avatarUrl: widget.avatarUrl,
            initials: widget.initials,
            uploading: _uploading,
          ),

          // ── Camera badge ────────────────────────────
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: badgeSize,
              height: badgeSize,
              decoration: BoxDecoration(
                color: _uploading ? AppColors.slate400 : AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.white, width: 2),
              ),
              child: _uploading
                  ? Padding(
                      padding: const EdgeInsets.all(5),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                  : Icon(
                      Icons.camera_alt_rounded,
                      size: badgeSize * 0.45,
                      color: AppColors.white,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Inner circle — network image OR gradient + initials fallback
// ─────────────────────────────────────────────────────────────────────────────

class _AvatarCircle extends StatelessWidget {
  const _AvatarCircle({
    required this.size,
    required this.avatarUrl,
    required this.initials,
    required this.uploading,
  });

  final double size;
  final String? avatarUrl;
  final String initials;
  final bool uploading;

  bool get _hasImage => avatarUrl != null && avatarUrl!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowSm,
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        // Gradient shown when no image
        gradient: _hasImage
            ? null
            : const LinearGradient(
                colors: [Color(0xFF2563EB), Color(0xFFF59E0B)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
      ),
      child: ClipOval(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Network image (when available)
            if (_hasImage)
              Image.network(
                avatarUrl!,
                fit: BoxFit.cover,
                errorBuilder: (ctx, err, st) => _InitialsFallback(
                  initials: initials,
                  size: size,
                ),
              )
            else
              _InitialsFallback(initials: initials, size: size),

            // Dim overlay while uploading
            if (uploading)
              Container(
                color: Colors.black.withOpacity(0.35),
              ),
          ],
        ),
      ),
    );
  }
}

class _InitialsFallback extends StatelessWidget {
  const _InitialsFallback({required this.initials, required this.size});
  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: initials.isNotEmpty
          ? Text(
              initials,
              style: AppTextStyles.headingLG.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.w700,
                fontSize: size * 0.30,
              ),
            )
          : Icon(Icons.person_rounded, size: size * 0.55, color: AppColors.white),
    );
  }
}
