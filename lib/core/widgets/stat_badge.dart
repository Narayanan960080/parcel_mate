import 'package:flutter/material.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';

/// Theme-adaptive stat card used in profile and elsewhere.
/// Reference: white card, gold value, muted label — matches light theme spec.
class StatBadge extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const StatBadge({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg    = isDark ? AppTheme.cardBg      : AppTheme.lightCardBg;
    final border    = isDark ? AppTheme.borderColor : AppTheme.lightBorderColor;
    final muted     = isDark ? AppTheme.mutedText   : AppTheme.lightMutedText;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 0.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppTheme.accentGold, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge!.copyWith(
              fontSize: 16,
              color: AppTheme.accentGold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              fontSize: 11,
              color: muted,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
