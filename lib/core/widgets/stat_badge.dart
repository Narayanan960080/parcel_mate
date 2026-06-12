import 'package:flutter/material.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';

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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppTheme.accentGold, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTheme.titleStyle.copyWith(fontSize: 16, color: AppTheme.accentGold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTheme.captionStyle.copyWith(fontSize: 11, color: AppTheme.mutedText),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
