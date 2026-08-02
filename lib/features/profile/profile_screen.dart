import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_metrics.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/providers/notification_prefs_provider.dart';
import '../../data/providers/profile_image_provider.dart';
import '../../data/providers/ui_providers.dart';
import '../../shared/animations/staggered_reveal.dart';
import '../../shared/widgets/settings_nav_tile.dart';
import '../../shared/widgets/settings_switch_tile.dart';
import '../../shared/widgets/user_avatar.dart';
import 'widgets/edit_profile_sheet.dart';
import 'widgets/photo_picker_sheet.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(authProvider).user;
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final profileImage = ref.watch(profileImageProvider);
    final notificationPrefs = ref.watch(notificationPrefsProvider);

    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xxl),
          children: [
            StaggeredReveal(
              index: 0,
              child: Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () => showPhotoPickerSheet(context, hasPhoto: profileImage != null),
                      child: UserAvatar(
                        radius: 40,
                        initials: user.initials,
                        imageBytes: profileImage,
                        editable: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(user.name, style: theme.textTheme.headlineMedium),
                    const SizedBox(height: 2),
                    Text(user.email, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            StaggeredReveal(index: 1, child: Text('Account', style: theme.textTheme.labelLarge)),
            const SizedBox(height: 10),
            StaggeredReveal(
              index: 2,
              child: Column(
                children: [
                  SettingsNavTile(
                    icon: Icons.person_outline_rounded,
                    label: 'Edit account info',
                    onTap: () => showEditProfileSheet(context, user),
                  ),
                  const SizedBox(height: 8),
                  SettingsNavTile(
                    icon: Icons.lock_outline_rounded,
                    label: 'Change password',
                    onTap: () => context.push('/change-password'),
                  ),
                  const SizedBox(height: 8),
                  SettingsNavTile(
                    icon: Icons.school_outlined,
                    label: 'Manage courses',
                    onTap: () => context.push('/courses'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            StaggeredReveal(index: 3, child: Text('Appearance', style: theme.textTheme.labelLarge)),
            const SizedBox(height: 10),
            StaggeredReveal(
              index: 4,
              child: SettingsSwitchTile(
                icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                label: isDark ? 'Dark theme' : 'Light theme',
                value: isDark,
                onChanged: (_) => ref.read(themeModeProvider.notifier).toggle(),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            StaggeredReveal(index: 5, child: Text('Notifications', style: theme.textTheme.labelLarge)),
            const SizedBox(height: 10),
            StaggeredReveal(
              index: 6,
              child: Column(
                children: [
                  SettingsSwitchTile(
                    icon: Icons.notifications_outlined,
                    label: 'Task reminders',
                    subtitle: 'Alerts for reminders you set on a task',
                    value: notificationPrefs.taskReminders,
                    onChanged: (v) => ref.read(notificationPrefsProvider.notifier).setTaskReminders(v),
                  ),
                  const SizedBox(height: 8),
                  SettingsSwitchTile(
                    icon: Icons.timer_outlined,
                    label: 'Study session nudges',
                    subtitle: 'A gentle nudge if a timer runs unusually long',
                    value: notificationPrefs.studySessionNudges,
                    onChanged: (v) => ref.read(notificationPrefsProvider.notifier).setStudySessionNudges(v),
                  ),
                  const SizedBox(height: 8),
                  SettingsSwitchTile(
                    icon: Icons.today_outlined,
                    label: 'Daily digest',
                    subtitle: 'One summary each morning of what is due',
                    value: notificationPrefs.dailyDigest,
                    onChanged: (v) => ref.read(notificationPrefsProvider.notifier).setDailyDigest(v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            StaggeredReveal(
              index: 7,
              child: OutlinedButton.icon(
                onPressed: () => _confirmLogout(context, ref),
                icon: const Icon(Icons.logout_rounded, color: AppColors.danger),
                label: const Text('Log out', style: TextStyle(color: AppColors.danger)),
                style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.danger)),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Center(child: Text('Student Personal Planner · v1.0.0', style: theme.textTheme.bodySmall)),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text("You'll need to sign back in to see your tasks."),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Log out')),
        ],
      ),
    );
    if (confirmed == true) {
      ref.read(authProvider.notifier).logout();
    }
  }
}
