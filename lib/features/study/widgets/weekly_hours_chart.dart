import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/course.dart';

class WeeklyHoursChart extends StatelessWidget {
  const WeeklyHoursChart({super.key, required this.hoursByCourse, required this.courses});

  /// courseId -> 7 values, oldest to newest (today last).
  final Map<String, List<double>> hoursByCourse;
  final List<Course> courses;

  static const _dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    double maxY = 0.5;
    for (var day = 0; day < 7; day++) {
      double total = 0;
      for (final c in courses) {
        total += hoursByCourse[c.id]?[day] ?? 0;
      }
      if (total > maxY) maxY = total;
    }
    maxY = (maxY * 1.35).clamp(1, 12);

    return BarChart(
      BarChartData(
        maxY: maxY,
        minY: 0,
        alignment: BarChartAlignment.spaceAround,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => theme.cardColor,
            tooltipBorder: BorderSide(color: theme.dividerColor),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${rod.toY.toStringAsFixed(1)}h',
                theme.textTheme.labelMedium!.copyWith(color: theme.textTheme.bodyLarge?.color),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i > 6) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_dayLabels[i], style: theme.textTheme.labelSmall),
                );
              },
            ),
          ),
        ),
        barGroups: List.generate(7, (day) {
          final stackItems = <BarChartRodStackItem>[];
          double runningTotal = 0;
          for (final course in courses) {
            final value = hoursByCourse[course.id]?[day] ?? 0;
            if (value <= 0) continue;
            final from = runningTotal;
            final to = runningTotal + value;
            stackItems.add(BarChartRodStackItem(from, to, AppColors.courseColorFor(course.colorIndex)));
            runningTotal = to;
          }
          return BarChartGroupData(
            x: day,
            barRods: [
              BarChartRodData(
                toY: runningTotal,
                width: 20,
                borderRadius: BorderRadius.circular(6),
                rodStackItems: stackItems,
                color: courses.isNotEmpty ? AppColors.courseColorFor(courses.first.colorIndex) : AppColors.amber,
              ),
            ],
          );
        }),
      ),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
    );
  }
}
