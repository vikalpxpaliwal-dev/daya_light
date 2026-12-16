import 'package:daya_light/core/theme/app_colors.dart';
import 'package:daya_light/core/theme/app_radius.dart';
import 'package:material_ui/material_ui.dart';

class ConnectionStatusChip extends StatelessWidget {
  const ConnectionStatusChip({
    super.key,
    required this.icon,
    required this.label,
    required this.isActive,
    this.activeColor = AppColors.success,
    this.activeBg = AppColors.successLight,
    this.inactiveColor = AppColors.textSecondary,
    this.inactiveBg = AppColors.surfaceVariant,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final Color activeColor;
  final Color activeBg;
  final Color inactiveColor;
  final Color inactiveBg;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fg = isActive ? activeColor : inactiveColor;
    final bg = isActive ? activeBg : inactiveBg;
    return Material(
      color: bg,
      borderRadius: AppRadius.pillBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.pillBorder,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
