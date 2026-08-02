import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_metrics.dart';
import '../../../data/providers/profile_image_provider.dart';

Future<void> showPhotoPickerSheet(BuildContext context, {required bool hasPhoto}) {
  return showModalBottomSheet(
    context: context,
    builder: (context) => _PhotoPickerSheet(hasPhoto: hasPhoto),
  );
}

class _PhotoPickerSheet extends ConsumerWidget {
  const _PhotoPickerSheet({required this.hasPhoto});

  final bool hasPhoto;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: theme.dividerColor, borderRadius: BorderRadius.circular(4)),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Profile photo', style: theme.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.md),
            _PhotoOption(
              icon: Icons.photo_camera_outlined,
              label: 'Take a photo',
              onTap: () async {
                Navigator.of(context).pop();
                await ref.read(profileImageProvider.notifier).pickFrom(ImageSource.camera);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            _PhotoOption(
              icon: Icons.photo_library_outlined,
              label: 'Choose from library',
              onTap: () async {
                Navigator.of(context).pop();
                await ref.read(profileImageProvider.notifier).pickFrom(ImageSource.gallery);
              },
            ),
            if (hasPhoto) ...[
              const SizedBox(height: AppSpacing.sm),
              _PhotoOption(
                icon: Icons.delete_outline_rounded,
                label: 'Remove current photo',
                color: AppColors.danger,
                onTap: () {
                  ref.read(profileImageProvider.notifier).remove();
                  Navigator.of(context).pop();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PhotoOption extends StatelessWidget {
  const _PhotoOption({required this.icon, required this.label, required this.onTap, this.color});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = color ?? theme.textTheme.bodyLarge?.color;

    return Material(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Row(
            children: [
              Icon(icon, size: 19, color: tint),
              const SizedBox(width: 12),
              Text(label, style: theme.textTheme.bodyLarge?.copyWith(color: tint)),
            ],
          ),
        ),
      ),
    );
  }
}
