import 'package:flutter/material.dart';
import '../models/item.dart';
import '../models/transaction.dart';
import '../services/inventory_store.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/dismiss_keyboard.dart';

class QuickLogScreen extends StatefulWidget {
  final StockTransaction? prefillFrom;

  final StockTransaction? editingTransaction;

  const QuickLogScreen({super.key, this.prefillFrom, this.editingTransaction});

  @override
  State<QuickLogScreen> createState() => _QuickLogScreenState();
}

class _QuickLogScreenState extends State<QuickLogScreen> {
  final _store = InventoryStore.instance;
  final _searchController = TextEditingController();
  String _query = '';

  final Map<String, double> _selected = {};
  Set<String> _sourceItemIds = {};

  @override
  void initState() {
    super.initState();
    final source = widget.editingTransaction ?? widget.prefillFrom;
    if (source != null) {
      final existingIds = _store.items.map((i) => i.id).toSet();
      for (final e in source.entries) {
        if (existingIds.contains(e.itemId)) {
          _selected[e.itemId] = e.quantity;
        }
      }
      _sourceItemIds = source.entries.map((e) => e.itemId).toSet();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggle(Item item) {
    setState(() {
      if (_selected.containsKey(item.id)) {
        _selected.remove(item.id);
      } else {
        _selected[item.id] = 1;
      }
    });
  }

  void _adjust(Item item, double delta) {
    setState(() {
      final current = _selected[item.id] ?? 0;
      final next = current + delta;
      if (next <= 0) {
        _selected.remove(item.id);
      } else {
        _selected[item.id] = next;
      }
    });
  }

  List<Item> get _defaultListSource {
    if (_sourceItemIds.isEmpty) return _store.favoriteItems;
    final items = _store.items
        .where((i) => i.isFavorite || _sourceItemIds.contains(i.id))
        .toList();
    items.sort((a, b) {
      final aFirst = _sourceItemIds.contains(a.id) ? 0 : 1;
      final bFirst = _sourceItemIds.contains(b.id) ? 0 : 1;
      if (aFirst != bFirst) return aFirst - bFirst;
      return a.name.compareTo(b.name);
    });
    return items;
  }

  String get _listHeader {
    if (widget.editingTransaction != null) return 'Items in this log';
    if (widget.prefillFrom != null) return 'Items from last time';
    return 'Quick select';
  }

  void _submit() {
    final entries = <TransactionEntry>[];
    for (final entry in _selected.entries) {
      final item = _store.items.where((i) => i.id == entry.key).toList();
      if (item.isEmpty) continue;
      entries.add(TransactionEntry(
        itemId: item.first.id,
        itemName: item.first.name,
        quantity: entry.value,
        unit: item.first.unit,
      ));
    }

    final editing = widget.editingTransaction;
    if (editing != null) {
      _store.editTransaction(editing.id, entries);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Log updated')),
      );
      return;
    }

    if (entries.isEmpty) return;
    _store.logTransaction(entries);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Logged ${entries.length} item${entries.length == 1 ? '' : 's'}')),
    );
  }

  String _formatQty(double q) => q == q.roundToDouble() ? q.toInt().toString() : q.toString();

  @override
  Widget build(BuildContext context) {
    final showingSearch = _query.trim().isNotEmpty;
    final listSource = showingSearch ? _store.search(_query) : _defaultListSource;

    return Scaffold(
      appBar: AppBar(
        leading: TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        leadingWidth: 90,
        title: Text(widget.editingTransaction != null ? 'Edit Log' : 'New Log'),
      ),
      body: ResponsiveBody(
        child: DismissKeyboard(child: Column(
          children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              decoration:  InputDecoration(
                hintText: 'Search items',
                prefixIcon: Icon(Icons.search, color: AppColors.textMuted),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                showingSearch ? 'Results' : _listHeader,
                style:  TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: listSource.isEmpty
                ? Center(
                    child: Text(
                      showingSearch
                          ? 'No items match "$_query"'
                          : (_sourceItemIds.isEmpty
                              ? 'Mark items as favorites to see them here.\nTap the star on any item.'
                              : 'The items from this log were removed from inventory.'),
                      textAlign: TextAlign.center,
                      style:  TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: listSource.length,
                    itemBuilder: (context, index) {
                      final item = listSource[index];
                      final selected = _selected.containsKey(item.id);
                      final qty = _selected[item.id] ?? 1;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: selected
                              ? Border.all(color: AppColors.accentSecondary, width: 1.5)
                              : null,
                        ),
                        child: Row(
                          children: [
                            Checkbox(
                              value: selected,
                              activeColor: AppColors.accentSecondary,
                              onChanged: (_) => _toggle(item),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.name,
                                      style:  TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary)),
                                  if (item.category != null)
                                    Text(item.category!,
                                        style:  TextStyle(
                                            fontSize: 12, color: AppColors.textSecondary)),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline, size: 20),
                              color: AppColors.accentSecondary,
                              onPressed: () => _adjust(item, -1),
                            ),
                            Container(
                              constraints: const BoxConstraints(minWidth: 44),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.accentSecondary
                                    : AppColors.surfaceElevated,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${_formatQty(qty)} ${item.unit}',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: selected ? Colors.white : AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline, size: 20),
                              color: AppColors.accentSecondary,
                              onPressed: () => _adjust(item, 1),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              onPressed: (_selected.isEmpty && widget.editingTransaction == null) ? null : _submit,
              style: FilledButton.styleFrom(backgroundColor: AppColors.accentSecondary),
              child: Text(
                widget.editingTransaction != null
                    ? 'Save changes'
                    : _selected.isEmpty
                        ? 'Select items to log'
                        : 'Log ${_selected.length} item${_selected.length == 1 ? '' : 's'}',
              ),
            ),
          ),
        ],
        )),
      ),
    );
  }
}
