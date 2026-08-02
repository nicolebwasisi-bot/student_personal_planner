import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_metrics.dart';
import 'google_logo.dart';

/// Follows Google's own "Sign in with Google" button guidelines: neutral
/// surface rather than brand-colored, the full four-color mark, and the
/// label set in Roboto Medium regardless of the app's own type system,
/// since that part of the mark is what Google asks integrators to keep.
class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? const Color(0xFF131314) : Colors.white;
    final foreground = isDark ? const Color(0xFFE3E3E3) : const Color(0xFF1F1F1F);
    final borderColor = isDark ? const Color(0xFF8E918F) : const Color(0xFF747775);

    return SizedBox(
      height: 52,
      width: double.infinity,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          onTap: isLoading ? null : onPressed,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: borderColor, width: 1),
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: AppMotion.fast,
                child: isLoading
                    ? SizedBox(
                        key: const ValueKey('loading'),
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.2, color: foreground),
                      )
                    : Row(
                        key: const ValueKey('label'),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const GoogleLogo(size: 18),
                          const SizedBox(width: 12),
                          Text(
                            label,
                            style: GoogleFonts.roboto(
                              color: foreground,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.15,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
