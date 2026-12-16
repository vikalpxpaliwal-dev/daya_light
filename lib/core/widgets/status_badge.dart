import 'package:daya_light/core/theme/app_colors.dart';
import 'package:daya_light/core/theme/app_radius.dart';
import 'package:material_ui/material_ui.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.icon,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData? icon;

  factory StatusBadge.fromStockStatus(String status) {
    switch (status.toUpperCase()) {
      case 'IN':
        return const StatusBadge(
          label: 'In Stock',
          backgroundColor: AppColors.successLight,
          foregroundColor: AppColors.success,
          icon: Icons.check_circle_outline_rounded,
        );
      case 'OUT':
        return const StatusBadge(
          label: 'Checked Out',
          backgroundColor: AppColors.infoLight,
          foregroundColor: AppColors.info,
          icon: Icons.outbox_rounded,
        );
      case 'MISSING':
        return const StatusBadge(
          label: 'Missing',
          backgroundColor: AppColors.errorLight,
          foregroundColor: AppColors.error,
          icon: Icons.warning_amber_rounded,
        );
      default:
        return StatusBadge(
          label: status,
          backgroundColor: AppColors.surfaceVariant,
          foregroundColor: AppColors.textSecondary,
        );
    }
  }

  factory StatusBadge.fromScanCategory(String category) {
    switch (category.toUpperCase()) {
      case 'FOUND':
        return const StatusBadge(
          label: 'FOUND',
          backgroundColor: AppColors.successLight,
          foregroundColor: AppColors.success,
        );
      case 'UNEXPECTED':
        return const StatusBadge(
          label: 'UNEXPECTED',
          backgroundColor: AppColors.warningLight,
          foregroundColor: AppColors.warning,
        );
      case 'UNAVAILABLE':
        return const StatusBadge(
          label: 'UNAVAILABLE',
          backgroundColor: AppColors.infoLight,
          foregroundColor: AppColors.info,
        );
      case 'MISSING':
        return const StatusBadge(
          label: 'MISSING',
          backgroundColor: AppColors.errorLight,
          foregroundColor: AppColors.error,
        );
      default:
        return StatusBadge(
          label: category.toUpperCase(),
          backgroundColor: AppColors.surfaceVariant,
          foregroundColor: AppColors.textSecondary,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadius.pillBorder,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foregroundColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: foregroundColor,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
