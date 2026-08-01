import 'dart:convert';
import '../models/item.dart';
import '../models/transaction.dart';

class BackupCodec {
  static String encode({
    required List<Item> items,
    required List<StockTransaction> transactions,
    required List<String> categoryOrder,
  }) {
    final data = {
      'version': 1,
      'items': items.map(_itemToJson).toList(),
      'transactions': transactions.map(_txToJson).toList(),
      'categoryOrder': categoryOrder,
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  static Map<String, dynamic> _itemToJson(Item i) => {
        'id': i.id,
        'name': i.name,
        'category': i.category,
        'subcategory': i.subcategory,
        'tags': i.tags,
        'attributes': i.attributes,
        'unit': i.unit,
        'quantity': i.quantity,
        'minQuantity': i.minQuantity,
        'iconIndex': i.iconIndex,
        'colorIndex': i.colorIndex,
        'notes': i.notes,
        'isFavorite': i.isFavorite,
        'lastUnitPrice': i.lastUnitPrice,
        'createdAt': i.createdAt.toIso8601String(),
        'updatedAt': i.updatedAt.toIso8601String(),
      };

  static Map<String, dynamic> _txToJson(StockTransaction t) => {
        'id': t.id,
        'date': t.date.toIso8601String(),
        'note': t.note,
        'entries': t.entries
            .map((e) => {
                  'itemId': e.itemId,
                  'itemName': e.itemName,
                  'quantity': e.quantity,
                  'unit': e.unit,
                })
            .toList(),
      };

  static ({List<Item> items, List<StockTransaction> transactions, List<String> categoryOrder}) decode(String jsonStr) {
    final raw = jsonDecode(jsonStr);
    if (raw is! Map || raw['items'] is! List) {
      throw const FormatException('This doesn\'t look like a FlexInventory backup.');
    }

    final items = (raw['items'] as List).map((e) {
      final m = e as Map<String, dynamic>;
      return Item(
        id: m['id'] as String,
        name: m['name'] as String,
        category: m['category'] as String?,
        subcategory: m['subcategory'] as String?,
        tags: (m['tags'] as List? ?? []).cast<String>(),
        attributes: (m['attributes'] as Map? ?? {}).cast<String, String>(),
        unit: m['unit'] as String? ?? 'pcs',
        quantity: (m['quantity'] as num?)?.toDouble() ?? 0,
        minQuantity: (m['minQuantity'] as num?)?.toDouble() ?? 0,
        iconIndex: (m['iconIndex'] as num?)?.toInt() ?? 0,
        colorIndex: (m['colorIndex'] as num?)?.toInt() ?? 0,
        notes: m['notes'] as String?,
        isFavorite: m['isFavorite'] as bool? ?? false,
        lastUnitPrice: (m['lastUnitPrice'] as num?)?.toDouble(),
        createdAt: m['createdAt'] != null ? DateTime.tryParse(m['createdAt']) : null,
        updatedAt: m['updatedAt'] != null ? DateTime.tryParse(m['updatedAt']) : null,
      );
    }).toList();

    final transactions = ((raw['transactions'] as List?) ?? []).map((e) {
      final m = e as Map<String, dynamic>;
      final entries = ((m['entries'] as List?) ?? []).map((en) {
        final em = en as Map<String, dynamic>;
        return TransactionEntry(
          itemId: em['itemId'] as String? ?? '',
          itemName: em['itemName'] as String? ?? '',
          quantity: (em['quantity'] as num?)?.toDouble() ?? 0,
          unit: em['unit'] as String? ?? '',
        );
      }).toList();
      return StockTransaction(
        id: m['id'] as String? ?? DateTime.now().microsecondsSinceEpoch.toString(),
        date: DateTime.tryParse(m['date'] as String? ?? '') ?? DateTime.now(),
        note: m['note'] as String?,
        entries: entries,
      );
    }).toList();

    final categoryOrder = ((raw['categoryOrder'] as List?) ?? []).cast<String>();

    return (items: items, transactions: transactions, categoryOrder: categoryOrder);
  }
}
