import 'package:daya_light/core/theme/app_colors.dart';
import 'package:daya_light/core/theme/app_spacing.dart';
import 'package:daya_light/core/widgets/status_badge.dart';
import 'package:daya_light/features/inventory/domain/entities/inventory_entities.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.item,
    this.scanCategory,
    this.onTap,
    this.trailing,
  });

  final InventoryItemEntity item;
  final String? scanCategory;
  final VoidCallback? onTap;
  final Widget? trailing;

  static final NumberFormat _currency =
      NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.displayName,
                          style: textTheme.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (item.modelNo != null &&
                            item.modelNo!.trim().isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Model: ${item.modelNo}',
                            style: textTheme.bodyMedium,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      StatusBadge.fromStockStatus(item.status),
                      if (scanCategory != null) ...[
                        const SizedBox(height: 4),
                        StatusBadge.fromScanCategory(scanCategory!),
                      ],
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xs,
                children: [
                  if (item.category != null && item.category!.isNotEmpty)
                    _MetaItem(
                      icon: Icons.category_outlined,
                      label: item.category!,
                    ),
                  if (item.location != null && item.location!.isNotEmpty)
                    _MetaItem(
                      icon: Icons.warehouse_outlined,
                      label: item.location!,
                    ),
                  if (item.rackId != null && item.rackId!.isNotEmpty)
                    _MetaItem(
                      icon: Icons.grid_view_outlined,
                      label: 'Rack ${item.rackId}',
                    ),
                  if (item.price != null)
                    _MetaItem(
                      icon: Icons.currency_rupee_rounded,
                      label: _currency.format(item.price),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              const Divider(),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  const Icon(
                    Icons.nfc_rounded,
                    size: 14,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      item.epc,
                      style: textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                        letterSpacing: 0.4,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }
}
