import 'package:flutter/material.dart';
import '../models/item.dart';
import '../services/inventory_store.dart';
import '../theme/app_theme.dart';

class InventoryFilters {
  final Set<String> categories;
  final Set<String> tags;
  final Set<StockStatus> statuses;

  const InventoryFilters({
    this.categories = const {},
    this.tags = const {},
    this.statuses = const {},
  });

  bool get isEmpty => categories.isEmpty && tags.isEmpty && statuses.isEmpty;
  int get activeCount => categories.length + tags.length + statuses.length;

  bool matches(Item item) {
    if (categories.isNotEmpty && !categories.contains(item.category ?? 'Uncategorized')) return false;
    if (tags.isNotEmpty && !item.tags.any(tags.contains)) return false;
    if (statuses.isNotEmpty && !statuses.contains(item.status)) return false;
    return true;
  }
}

Future<InventoryFilters?> showInventoryFilterSheet(BuildContext context, InventoryFilters current) {
  return showModalBottomSheet<InventoryFilters>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (context) => _FilterSheet(current: current),
  );
}

class _FilterSheet extends StatefulWidget {
  final InventoryFilters current;
  const _FilterSheet({required this.current});

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late Set<String> _categories = Set.of(widget.current.categories);
  late Set<String> _tags = Set.of(widget.current.tags);
  late Set<StockStatus> _statuses = Set.of(widget.current.statuses);

  static const _statusLabels = {
    StockStatus.normal: 'Normal',
    StockStatus.low: 'Low',
    StockStatus.empty: 'Empty',
  };

  @override
  Widget build(BuildContext context) {
    final store = InventoryStore.instance;
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ListView(
            controller: scrollController,
            children: [
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Text('Filters', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  TextButton(
                    onPressed: () => setState(() {
                      _categories = {};
                      _tags = {};
                      _statuses = {};
                    }),
                    child: const Text('Clear'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
               Text('Status', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: StockStatus.values.map((s) {
                  final selected = _statuses.contains(s);
                  return FilterChip(
                    label: Text(_statusLabels[s]!),
                    selected: selected,
                    onSelected: (v) => setState(() => v ? _statuses.add(s) : _statuses.remove(s)),
                    selectedColor: AppColors.accentSecondary.withValues(alpha: 0.2),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              if (store.allCategories.isNotEmpty) ...[
                 Text('Category', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: store.allCategories.map((c) {
                    final selected = _categories.contains(c);
                    return FilterChip(
                      label: Text(c),
                      selected: selected,
                      onSelected: (v) => setState(() => v ? _categories.add(c) : _categories.remove(c)),
                      selectedColor: AppColors.accentSecondary.withValues(alpha: 0.2),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
              ],
              if (store.allTags.isNotEmpty) ...[
                 Text('Tags', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: store.allTags.map((t) {
                    final selected = _tags.contains(t);
                    return FilterChip(
                      label: Text(t),
                      selected: selected,
                      onSelected: (v) => setState(() => v ? _tags.add(t) : _tags.remove(t)),
                      selectedColor: AppColors.accentSecondary.withValues(alpha: 0.2),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => Navigator.pop(
                  context,
                  InventoryFilters(categories: _categories, tags: _tags, statuses: _statuses),
                ),
                child: const Text('Apply filters'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}
