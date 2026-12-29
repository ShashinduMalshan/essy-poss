import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:flutter/material.dart';

enum EssyStatusTone {
  success,
  warning,
  error,
  primary,
  neutral,
}

/// Compact rounded pill badge for offline readiness, stock alerts, and staff status.
class EssyStatusBadge extends StatelessWidget {
  const EssyStatusBadge({
    super.key,
    required this.label,
    this.tone = EssyStatusTone.success,
    this.showDot = false,
    this.compact = false,
  });

  final String label;
  final EssyStatusTone tone;
  final bool showDot;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ext = context.essyColors;

    final (Color bg, Color fg, Color dot) = switch (tone) {
      EssyStatusTone.success => (
          ext.successContainer,
          ext.onSuccessContainer,
          ext.success,
        ),
      EssyStatusTone.warning => (
          ext.warningContainer,
          ext.onWarningContainer,
          ext.warning,
        ),
      EssyStatusTone.error => (
          colors.errorContainer,
          colors.onErrorContainer,
          colors.error,
        ),
      EssyStatusTone.primary => (
          colors.primaryContainer,
          colors.onPrimaryContainer,
          colors.primary,
        ),
      EssyStatusTone.neutral => (
          colors.surfaceContainerHighest,
          colors.onSurfaceVariant,
          colors.outline,
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: ShapeDecoration(
        color: bg,
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: compact ? 6 : 8,
              height: compact ? 6 : 8,
              decoration: BoxDecoration(
                color: dot,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: compact ? 4 : 6),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: (compact
                      ? theme.textTheme.labelSmall
                      : theme.textTheme.labelMedium)
                  ?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
