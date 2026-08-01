import 'package:flutter/material.dart';
import 'add_edit_item_screen.dart';
import 'item_detail_screen.dart';
import 'category_order_screen.dart';
import 'inventory_filter_sheet.dart';
import '../models/item.dart';
import '../services/inventory_store.dart';
import '../widgets/item_card.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/dismiss_keyboard.dart';
import '../l10n/strings.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _store = InventoryStore.instance;
  final _searchController = TextEditingController();
  String _query = '';
  InventoryFilters _filters = const InventoryFilters();

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onStoreChanged() => setState(() {});

  Future<void> _openAddItem() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddEditItemScreen()));
  }

  Future<void> _openDetail(Item item) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item)));
  }

  Future<void> _openFilters() async {
    final result = await showInventoryFilterSheet(context, _filters);
    if (result != null) setState(() => _filters = result);
  }

  Map<String, List<Item>> _groupByCategory(List<Item> items) {
    final grouped = <String, List<Item>>{};
    for (final item in items) {
      final key = item.category ?? 'Uncategorized';
      grouped.putIfAbsent(key, () => []).add(item);
    }
    final namedKeys = grouped.keys.where((k) => k != 'Uncategorized');
    final ordered = _store.orderedCategories(namedKeys);
    final sortedKeys = [...ordered, if (grouped.containsKey('Uncategorized')) 'Uncategorized'];
    return {for (final k in sortedKeys) k: grouped[k]!};
  }

  @override
  Widget build(BuildContext context) {
    final searched = _store.search(_query);
    final results = _filters.isEmpty ? searched : searched.where(_filters.matches).toList();
    final grouped = _groupByCategory(results);
    final wide = isWide(context);
    final columns = wide ? (MediaQuery.of(context).size.width / 380).floor().clamp(2, 4) : 1;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: Text(Strings.navInventory),
        actions: [
          IconButton(
            icon:  Icon(Icons.reorder, color: AppColors.textSecondary),
            tooltip: Strings.reorderCategories,
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CategoryOrderScreen())),
          ),
          Stack(
            children: [
              IconButton(
                icon:  Icon(Icons.filter_list, color: AppColors.textSecondary),
                tooltip: Strings.filters,
                onPressed: _openFilters,
              ),
              if (_filters.activeCount > 0)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(color: AppColors.accentSecondary, shape: BoxShape.circle),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.add_circle, color: AppColors.accent, size: 30),
            onPressed: _openAddItem,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: DismissKeyboard(
        child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: Strings.searchHint,
                prefixIcon:  Icon(Icons.search, color: AppColors.textMuted),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon:  Icon(Icons.close, color: AppColors.textMuted),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                          FocusManager.instance.primaryFocus?.unfocus();
                        },
                      ),
              ),
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? Center(
                    child: Text(
                      _query.isEmpty && _filters.isEmpty ? Strings.inventoryEmpty : Strings.noItemsMatch,
                      style:  TextStyle(fontSize: 16, color: AppColors.textSecondary),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.only(bottom: 24),
                    children: [
                      for (final group in grouped.entries) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 16, 6),
                          child: Row(
                            children: [
                              Text(group.key,
                                  style:  TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                              const SizedBox(width: 8),
                              Text('${group.value.length}', style:  TextStyle(fontSize: 13, color: AppColors.textMuted)),
                            ],
                          ),
                        ),
                        if (columns > 1)
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: columns,
                              childAspectRatio: 2.6,
                            ),
                            itemCount: group.value.length,
                            itemBuilder: (context, i) {
                              final item = group.value[i];
                              return ItemCard(
                                item: item,
                                onTap: () => _openDetail(item),
                                onToggleFavorite: () => _store.toggleFavorite(item.id),
                              );
                            },
                          )
                        else
                          for (final item in group.value)
                            ItemCard(
                              item: item,
                              onTap: () => _openDetail(item),
                              onToggleFavorite: () => _store.toggleFavorite(item.id),
                            ),
                      ],
                    ],
                  ),
          ),
        ],
        ),
      ),
    );
  }
}
