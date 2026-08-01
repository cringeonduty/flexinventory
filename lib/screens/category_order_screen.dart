import 'package:flutter/material.dart';
import '../services/inventory_store.dart';
import '../theme/app_theme.dart';

class CategoryOrderScreen extends StatefulWidget {
  const CategoryOrderScreen({super.key});

  @override
  State<CategoryOrderScreen> createState() => _CategoryOrderScreenState();
}

class _CategoryOrderScreenState extends State<CategoryOrderScreen> {
  late List<String> _order;

  @override
  void initState() {
    super.initState();
    final store = InventoryStore.instance;
    _order = store.orderedCategories(store.allCategories);
  }

  void _save() {
    InventoryStore.instance.setCategoryOrder(_order);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reorder categories'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: _order.isEmpty
          ?  Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No categories yet -- add categories to items first.',
                  style: TextStyle(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _order.length,
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  if (newIndex > oldIndex) newIndex -= 1;
                  final item = _order.removeAt(oldIndex);
                  _order.insert(newIndex, item);
                });
              },
              itemBuilder: (context, index) {
                final category = _order[index];
                return Container(
                  key: ValueKey(category),
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(category,
                            style:  TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500)),
                      ),
                       Icon(Icons.drag_handle, color: AppColors.textMuted),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
