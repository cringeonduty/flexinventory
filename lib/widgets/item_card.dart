import 'package:flutter/material.dart';
import 'cross_platform_image.dart';
import '../models/item.dart';
import '../theme/app_theme.dart';
import '../theme/app_icons.dart';

class ItemCard extends StatelessWidget {
  final Item item;
  final VoidCallback? onTap;
  final ValueChanged<double>? onAdjust;
  final VoidCallback? onToggleFavorite;

  const ItemCard({
    super.key,
    required this.item,
    this.onTap,
    this.onAdjust,
    this.onToggleFavorite,
  });

  Color _statusColor(StockStatus status) {
    switch (status) {
      case StockStatus.normal:
        return AppColors.statusNormal;
      case StockStatus.low:
        return AppColors.statusLow;
      case StockStatus.empty:
        return AppColors.statusEmpty;
    }
  }

  String _formatQuantity(double q) {
    return q == q.roundToDouble() ? q.toInt().toString() : q.toString();
  }

  @override
  Widget build(BuildContext context) {
    final itemColor = AppIcons.colorChoices[item.colorIndex];

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: itemColor.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(14),
              ),
              child: item.imagePath != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: buildFileImage(item.imagePath!),
                    )
                  : Icon(AppIcons.all[item.iconIndex], color: itemColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style:  TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (item.subcategory != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.subcategory!,
                      style:  TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _statusColor(item.status),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${_formatQuantity(item.quantity)} ${item.unit}',
                        style:  TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  if (item.tags.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: item.tags.take(4).map((tag) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            tag,
                            style:  TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
            if (onToggleFavorite != null)
              IconButton(
                onPressed: onToggleFavorite,
                icon: Icon(
                  item.isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                  color: item.isFavorite ? AppColors.accentSecondary : AppColors.textMuted,
                ),
                visualDensity: VisualDensity.compact,
              ),
            if (onAdjust != null) ...[
              const SizedBox(width: 4),
              Column(
                children: [
                  _StepperButton(icon: Icons.remove, onTap: () => onAdjust!(-1)),
                  const SizedBox(height: 6),
                  _StepperButton(icon: Icons.add, onTap: () => onAdjust!(1)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _StepperButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: AppColors.textPrimary),
      ),
    );
  }
}
