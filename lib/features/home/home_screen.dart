import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_metrics.dart';
import '../../data/models/task.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/providers/profile_image_provider.dart';
import '../../data/providers/task_provider.dart';
import '../../data/providers/ui_providers.dart';
import '../../shared/animations/staggered_reveal.dart';
import '../../shared/widgets/offline_banner.dart';
import '../../shared/widgets/task_card.dart';
import '../../shared/widgets/user_avatar.dart';
import 'widgets/quick_stats.dart';
import 'widgets/week_strip.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(authProvider).user;
    final profileImage = ref.watch(profileImageProvider);
    final selectedDay = ref.watch(selectedDayProvider);
    final today = DateTime.now();
    final isToday = selectedDay.year == today.year && selectedDay.month == today.month && selectedDay.day == today.day;
    final dayTasks = ref.watch(tasksForDayProvider(selectedDay));

    final hour = today.hour;
    final greeting = hour < 12 ? 'Good morning' : (hour < 17 ? 'Good afternoon' : 'Good evening');

    return Scaffold(
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 76),
        child: FloatingActionButton.extended(
          onPressed: () => context.push('/task/new'),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Task'),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => Future.delayed(const Duration(milliseconds: 700)),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
                sliver: SliverToBoxAdapter(
                  child: StaggeredReveal(
                    index: 0,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(greeting, style: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodySmall?.color)),
                              const SizedBox(height: 2),
                              Text(user?.name.split(' ').first ?? 'there', style: theme.textTheme.displaySmall),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => context.go('/profile'),
                          child: UserAvatar(
                            radius: 22,
                            initials: user?.initials ?? '?',
                            imageBytes: profileImage,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                sliver: const SliverToBoxAdapter(child: OfflineBanner()),
              ),
              SliverToBoxAdapter(
                child: StaggeredReveal(index: 1, child: const WeekStrip()),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
                sliver: SliverToBoxAdapter(
                  child: StaggeredReveal(index: 2, child: const QuickStats()),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isToday ? 'Today' : DateFormat('EEEE, MMM d').format(selectedDay),
                        style: theme.textTheme.headlineSmall,
                      ),
                      Text('${dayTasks.length} ${dayTasks.length == 1 ? 'item' : 'items'}', style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
              if (dayTasks.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xxl),
                    child: StaggeredReveal(
                      index: 3,
                      child: Column(
                        children: [
                          Icon(Icons.self_improvement_rounded, size: 40, color: theme.textTheme.bodySmall?.color),
                          const SizedBox(height: 12),
                          Text('Nothing on the books', style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            'Tap the + button to add something for this day.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, 140),
                  sliver: SliverList.separated(
                    itemCount: dayTasks.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final task = dayTasks[index];
                      return StaggeredReveal(
                        index: index + 3,
                        baseDelay: const Duration(milliseconds: 30),
                        child: TaskCard(
                          task: task,
                          onTap: () => context.push('/task/${task.id}'),
                          onToggleComplete: (checked) => ref.read(taskListProvider.notifier).setStatus(
                                task.id,
                                checked ? TaskStatus.completed : TaskStatus.pending,
                              ),
                          onRestore: () => ref.read(taskListProvider.notifier).setStatus(task.id, TaskStatus.pending),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
