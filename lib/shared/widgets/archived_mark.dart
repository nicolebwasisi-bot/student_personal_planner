import 'package:flutter/material.dart';

/// Stands in for the checkbox on an archived task. A checkbox would imply
/// tapping it marks the task done, which isn't what archived means, so
/// this reads as inert unless a restore action is wired up.
class ArchivedMark extends StatelessWidget {
  const ArchivedMark({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mark = SizedBox(
      width: 40,
      height: 40,
      child: Center(
        child: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: theme.dividerColor, width: 1.6),
          ),
          child: Icon(Icons.inventory_2_outlined, size: 13, color: theme.textTheme.bodySmall?.color),
        ),
      ),
    );

    if (onTap == null) return mark;

    return Tooltip(
      message: 'Restore to pending',
      child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: mark),
    );
  }
}
