import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Shows the picked profile photo when there is one, otherwise falls back
/// to a tinted circle with the user's initials.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.radius,
    required this.initials,
    this.imageBytes,
    this.editable = false,
  });

  final double radius;
  final String initials;
  final Uint8List? imageBytes;
  final bool editable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: scheme.primary.withValues(alpha: 0.18),
      backgroundImage: imageBytes != null ? MemoryImage(imageBytes!) : null,
      child: imageBytes == null
          ? Text(
              initials,
              style: (radius >= 34 ? theme.textTheme.displaySmall : theme.textTheme.titleSmall)
                  ?.copyWith(color: scheme.primary),
            )
          : null,
    );

    if (!editable) return avatar;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        Positioned(
          right: -2,
          bottom: -2,
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: scheme.primary,
              shape: BoxShape.circle,
              border: Border.all(color: theme.scaffoldBackgroundColor, width: 2),
            ),
            child: const Icon(Icons.camera_alt_rounded, size: 14, color: Color(0xFF241704)),
          ),
        ),
      ],
    );
  }
}
