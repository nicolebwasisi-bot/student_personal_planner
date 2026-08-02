import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_metrics.dart';
import '../../data/providers/connectivity_provider.dart';

/// The non-blocking offline indicator from the activity diagram: quiet,
/// collapses to nothing the moment the app is back online.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isOffline = ref.watch(isOfflineProvider);

    return AnimatedSize(
      duration: AppMotion.normal,
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      child: !isOffline
          ? const SizedBox(width: double.infinity)
          : Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.amber.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.amber.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.cloud_off_rounded, size: 16, color: AppColors.amber),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "You're offline. New tasks will sync once you're back.",
                      style: theme.textTheme.bodySmall?.copyWith(color: AppColors.amber),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
