import 'package:flutter/material.dart';

import '../../core/theme/app_metrics.dart';

/// Custom completion toggle. A plain Checkbox reads as a form control;
/// this reads as "marking something done" with a small overshoot bounce.
class TaskCheckbox extends StatefulWidget {
  const TaskCheckbox({super.key, required this.checked, required this.onChanged, this.color});

  final bool checked;
  final ValueChanged<bool> onChanged;
  final Color? color;

  @override
  State<TaskCheckbox> createState() => _TaskCheckboxState();
}

class _TaskCheckboxState extends State<TaskCheckbox> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.normal,
      value: widget.checked ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(covariant TaskCheckbox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.checked != oldWidget.checked) {
      widget.checked ? _controller.forward() : _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = widget.color ?? scheme.primary;
    final borderColor = scheme.outline;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => widget.onChanged(!widget.checked),
      child: SizedBox(
        width: 40,
        height: 40,
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = _controller.value;
              final overshoot = Curves.easeOutBack.transform(t);
              return Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color.lerp(Colors.transparent, accent, t),
                  border: Border.all(
                    color: Color.lerp(borderColor, accent, t) ?? borderColor,
                    width: 1.6,
                  ),
                ),
                child: Transform.scale(
                  scale: overshoot,
                  child: Opacity(
                    opacity: t,
                    child: Icon(Icons.check_rounded, size: 15, color: scheme.surface),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
