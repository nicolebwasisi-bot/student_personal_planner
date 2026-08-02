import 'package:flutter/material.dart';

import '../../../core/theme/app_metrics.dart';
import '../../../data/mock/mock_data.dart';
import '../../../shared/widgets/google_logo.dart';
import '../../../shared/widgets/user_avatar.dart';

/// Stands in for the native Google account chooser. Resolves true if the
/// one listed account got picked, false if the sheet was dismissed.
Future<bool> showGoogleAccountSheet(BuildContext context) async {
  final picked = await showModalBottomSheet<bool>(
    context: context,
    builder: (context) => const _GoogleAccountSheet(),
  );
  return picked ?? false;
}

class _GoogleAccountSheet extends StatelessWidget {
  const _GoogleAccountSheet();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = MockData.currentUser;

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
            const Row(
              children: [
                GoogleLogo(size: 20),
                SizedBox(width: 10),
                Text('Choose an account'),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'to continue to Student Personal Planner',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.lg),
            Material(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.md),
                onTap: () => Navigator.of(context).pop(true),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: Row(
                    children: [
                      UserAvatar(radius: 20, initials: user.initials),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.name, style: theme.textTheme.bodyLarge),
                            Text(user.email, style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
