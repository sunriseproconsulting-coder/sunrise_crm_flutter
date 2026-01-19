import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// A tappable label:value row for lead details
class LeadInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onTap;
  final bool isEditable;
  final IconData? icon;

  const LeadInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.onTap,
    this.isEditable = true,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 18,
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
              const SizedBox(width: 8),
            ],
            // Label
            SizedBox(
              width: 90,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
            ),
            // Value with optional underline for editable
            Expanded(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                  decoration: (isEditable && onTap != null)
                      ? TextDecoration.underline
                      : null,
                  decorationStyle: TextDecorationStyle.dotted,
                  decorationColor: isDark
                      ? AppColors.textSecondaryDark.withOpacity(0.5)
                      : AppColors.textSecondaryLight.withOpacity(0.5),
                ),
                textAlign: TextAlign.right,
              ),
            ),
            if (isEditable && onTap != null) ...[
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right,
                size: 16,
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
