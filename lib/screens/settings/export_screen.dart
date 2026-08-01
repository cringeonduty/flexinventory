import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/inventory_store.dart';
import '../../theme/app_theme.dart';

class ExportScreen extends StatelessWidget {
  const ExportScreen({super.key});

  String _buildText() {
    final items = InventoryStore.instance.items;
    if (items.isEmpty) return 'No items yet.';
    final buffer = StringBuffer();
    for (final item in items) {
      final category = item.category ?? 'Uncategorized';
      buffer.writeln('${item.name} — $category — ${item.quantity == item.quantity.roundToDouble() ? item.quantity.toInt() : item.quantity} ${item.unit}');
    }
    return buffer.toString().trim();
  }

  @override
  Widget build(BuildContext context) {
    final text = _buildText();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Export data'),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: text));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Copied to clipboard')),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Text(
              'A plain-text list of your current inventory, ready to paste into a message, note, or spreadsheet.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(text, style:  TextStyle(color: AppColors.textPrimary)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
