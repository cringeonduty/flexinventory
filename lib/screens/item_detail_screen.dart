import 'package:flutter/material.dart';
import '../widgets/cross_platform_image.dart';
import '../models/item.dart';
import '../services/inventory_store.dart';
import '../services/app_settings.dart';
import '../theme/app_theme.dart';
import '../theme/app_icons.dart';
import '../utils/units.dart';
import '../utils/parsing.dart';
import '../utils/responsive.dart';
import '../l10n/strings.dart';
import 'add_edit_item_screen.dart';

class ItemDetailScreen extends StatefulWidget {
  final Item item;

  const ItemDetailScreen({super.key, required this.item});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  late Item _item;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
  }

  String _formatNum(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  Future<void> _editMinQuantity() async {
    final controller = TextEditingController(text: _formatNum(_item.minQuantity));
    final result = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Minimum quantity'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(hintText: 'e.g. 10'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(Strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, parseLocaleDouble(controller.text)),
            child: Text(Strings.save),
          ),
        ],
      ),
    );
    if (result == null) return;
    final updated = _item.copyWith(minQuantity: result);
    InventoryStore.instance.updateItem(updated);
    setState(() => _item = updated);
  }

  Future<void> _edit() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddEditItemScreen(existingItem: _item)),
    );
    final refreshed = InventoryStore.instance.items
        .where((i) => i.id == _item.id)
        .toList();
    if (refreshed.isEmpty) {
      if (mounted) Navigator.pop(context);
      return;
    }
    setState(() => _item = refreshed.first);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete item?'),
        content: Text('This will permanently remove "${_item.name}".'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(Strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(Strings.deleteItem, style: const TextStyle(color: AppColors.statusEmpty)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final messenger = ScaffoldMessenger.of(context);
    final removed = InventoryStore.instance.deleteItem(_item.id);
    if (mounted) Navigator.pop(context);
    if (removed != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('"${removed.name}" deleted'),
          action: SnackBarAction(
            label: Strings.undo,
            onPressed: () => InventoryStore.instance.restoreItem(removed),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = AppIcons.colorChoices[_item.colorIndex];
    final breadcrumb =
        [_item.category, _item.subcategory].whereType<String>().toList();

    return Scaffold(
      appBar: AppBar(title: Text(_item.name)),
      body: ResponsiveBody(
        child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: _item.imagePath != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: buildFileImage(_item.imagePath!),
                        )
                      : Icon(AppIcons.all[_item.iconIndex], color: color, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                       Text('Category',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                      const SizedBox(height: 4),
                      breadcrumb.isEmpty
                          ?  Text('Uncategorized',
                              style: TextStyle(color: AppColors.textMuted))
                          : Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                for (int i = 0; i < breadcrumb.length; i++) ...[
                                  Text(
                                    breadcrumb[i],
                                    style: const TextStyle(
                                      color: AppColors.accentSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (i != breadcrumb.length - 1)
                                     Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 4),
                                      child: Icon(Icons.chevron_right,
                                          size: 16, color: AppColors.textMuted),
                                    ),
                                ],
                              ],
                            ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _DetailRow(label: 'Stock', value: '${_formatNum(_item.quantity)} ${_item.unit}'),
          if (Units.siblings(_item.unit).isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '≈ ' +
                    Units.siblings(_item.unit)
                        .map((u) {
                          final converted = Units.convert(_item.quantity, _item.unit, u.code);
                          return converted == null ? null : '${_formatNum(converted)} ${u.code}';
                        })
                        .whereType<String>()
                        .join(' · '),
                style:  TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ),
          _DetailRow(
            label: 'Minimum quantity',
            value: '${_formatNum(_item.minQuantity)} ${_item.unit}',
            onEdit: _editMinQuantity,
          ),
          if (_item.lastUnitPrice != null) ...[
            _DetailRow(
              label: 'Last purchase price',
              value: '${AppSettings.instance.currency.symbol}${_item.lastUnitPrice!.toStringAsFixed(2)} / ${_item.unit}',
            ),
            _DetailRow(
              label: 'Total value in stock',
              value: '${AppSettings.instance.currency.symbol}${(_item.quantity * _item.lastUnitPrice!).toStringAsFixed(2)}',
            ),
          ],
          if (_item.attributes.isNotEmpty)
            ..._item.attributes.entries.map(
              (e) => _DetailRow(label: e.key, value: e.value),
            ),
          if (_item.tags.isNotEmpty)
            _DetailRow(label: 'Tags', value: _item.tags.join(', ')),
          _DetailRow(
            label: 'Notes',
            value: (_item.notes == null || _item.notes!.isEmpty) ? 'Not set' : _item.notes!,
          ),
          if (_item.noteImagePaths.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SizedBox(
                height: 72,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _item.noteImagePaths.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) => ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: buildFileImage(_item.noteImagePaths[i], width: 72, height: 72),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _edit,
                  child: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _delete,
                  style: FilledButton.styleFrom(backgroundColor: AppColors.statusEmpty),
                  child: Text(Strings.deleteItem),
                ),
              ),
            ],
          ),
        ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onEdit;

  const _DetailRow({required this.label, required this.value, this.onEdit});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 1),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      color: AppColors.surface,
      child: Row(
        children: [
          Expanded(
            child: Text(label, style:  TextStyle(color: AppColors.textSecondary)),
          ),
          Text(value,
              style:  TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500)),
          if (onEdit != null) ...[
            const SizedBox(width: 6),
            InkWell(
              onTap: onEdit,
              child: const Icon(Icons.edit, size: 16, color: AppColors.accentSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
