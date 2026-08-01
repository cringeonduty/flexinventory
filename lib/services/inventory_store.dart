import 'package:flutter/foundation.dart';
import '../models/item.dart';
import '../models/transaction.dart';
import '../utils/backup_codec.dart';
import 'app_settings.dart';
import 'notification_service.dart';
import 'persistence_service.dart';

class InventoryStore extends ChangeNotifier {
  InventoryStore._();
  static final InventoryStore instance = InventoryStore._();

  final List<Item> _items = [];
  final List<StockTransaction> _transactions = [];
  bool _hydrated = false;

  Future<void> hydrate() async {
    final json = await PersistenceService.loadInventoryJson();
    if (json != null && json.isNotEmpty) {
      try {
        final decoded = BackupCodec.decode(json);
        _items
          ..clear()
          ..addAll(decoded.items);
        _transactions
          ..clear()
          ..addAll(decoded.transactions);
        _categoryOrder = decoded.categoryOrder;
      } catch (_) {
      }
    }
    _hydrated = true;
  }

  @override
  void notifyListeners() {
    super.notifyListeners();
    if (_hydrated) _persist();
  }

  Future<void> _persist() async {
    final json = BackupCodec.encode(
      items: _items,
      transactions: _transactions,
      categoryOrder: _categoryOrder,
    );
    await PersistenceService.saveInventoryJson(json);
  }

  List<String> _categoryOrder = [];
  List<String> get categoryOrder => List.unmodifiable(_categoryOrder);

  void setCategoryOrder(List<String> order) {
    _categoryOrder = order;
    notifyListeners();
  }

  List<String> orderedCategories(Iterable<String> present) {
    final presentSet = present.toSet();
    final ordered = <String>[];
    for (final c in _categoryOrder) {
      if (presentSet.contains(c)) ordered.add(c);
    }
    final remaining = presentSet.difference(ordered.toSet()).toList()..sort();
    return [...ordered, ...remaining];
  }

  List<Item> get items => List.unmodifiable(_items);
  List<StockTransaction> get transactions => List.unmodifiable(_transactions);

  final Set<String> _notifiedLowStockIds = {};

  void _maybeNotifyLowStock(Item item) {
    if (!AppSettings.instance.lowStockNotificationsEnabled) return;
    if (item.status == StockStatus.normal) {
      _notifiedLowStockIds.remove(item.id);
      return;
    }
    if (_notifiedLowStockIds.contains(item.id)) return;
    _notifiedLowStockIds.add(item.id);
    NotificationService.instance.notifyLowStock(item);
  }

  List<Item> search(String query) {
    if (query.trim().isEmpty) return items;
    return _items.where((item) => item.matchesQuery(query)).toList();
  }

  void addItem(Item item) {
    _items.add(item);
    notifyListeners();
  }

  void updateItem(Item updated) {
    final index = _items.indexWhere((i) => i.id == updated.id);
    if (index != -1) {
      final old = _items[index];
      _items[index] = updated;
      if (old.name != updated.name) {
        _renameInTransactions(updated.id, updated.name);
      }
      notifyListeners();
    }
  }

  void _renameInTransactions(String itemId, String newName) {
    for (var i = 0; i < _transactions.length; i++) {
      final tx = _transactions[i];
      if (!tx.entries.any((e) => e.itemId == itemId)) continue;
      final newEntries = tx.entries
          .map((e) => e.itemId == itemId
              ? TransactionEntry(itemId: e.itemId, itemName: newName, quantity: e.quantity, unit: e.unit)
              : e)
          .toList();
      _transactions[i] = StockTransaction(id: tx.id, date: tx.date, note: tx.note, entries: newEntries);
    }
  }

  Item? deleteItem(String id) {
    final index = _items.indexWhere((i) => i.id == id);
    if (index == -1) return null;
    final removed = _items.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreItem(Item item) {
    _items.add(item);
    notifyListeners();
  }

  void adjustQuantity(String id, double delta) {
    final index = _items.indexWhere((i) => i.id == id);
    if (index == -1) return;
    final current = _items[index];
    final next = (current.quantity + delta).clamp(0, double.infinity);
    final updated = current.copyWith(quantity: next.toDouble());
    _items[index] = updated;
    _maybeNotifyLowStock(updated);
    notifyListeners();
  }

  void restock(String id, double quantityAdded, double? pricePerUnit) {
    final index = _items.indexWhere((i) => i.id == id);
    if (index == -1) return;
    final current = _items[index];
    final next = current.quantity + quantityAdded;
    final updated = current.copyWith(
      quantity: next,
      lastUnitPrice: pricePerUnit ?? current.lastUnitPrice,
    );
    _items[index] = updated;
    _maybeNotifyLowStock(updated);
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final index = _items.indexWhere((i) => i.id == id);
    if (index == -1) return;
    _items[index] =
        _items[index].copyWith(isFavorite: !_items[index].isFavorite);
    notifyListeners();
  }

  List<Item> get favoriteItems => _items.where((i) => i.isFavorite).toList();

  List<Item> get lowStockItems {
    final result =
        _items.where((i) => i.status != StockStatus.normal).toList();
    result.sort((a, b) {
      if (a.status == b.status) return a.name.compareTo(b.name);
      return a.status == StockStatus.empty ? -1 : 1;
    });
    return result;
  }

  StockTransaction logTransaction(List<TransactionEntry> entries,
      {String? note}) {
    for (final e in entries) {
      adjustQuantity(e.itemId, -e.quantity);
    }
    final tx = StockTransaction(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      date: DateTime.now(),
      note: note,
      entries: entries,
    );
    _transactions.insert(0, tx);
    notifyListeners();
    return tx;
  }

  StockTransaction? get lastTransaction =>
      _transactions.isEmpty ? null : _transactions.first;

  void editTransaction(String txId, List<TransactionEntry> newEntries) {
    final index = _transactions.indexWhere((t) => t.id == txId);
    if (index == -1) return;
    final old = _transactions[index];
    for (final e in old.entries) {
      adjustQuantity(e.itemId, e.quantity); // undo original deduction
    }
    for (final e in newEntries) {
      adjustQuantity(e.itemId, -e.quantity); // apply new deduction
    }
    _transactions[index] = StockTransaction(
      id: old.id,
      date: old.date,
      note: old.note,
      entries: newEntries,
    );
    notifyListeners();
  }

  List<StockTransaction> transactionsBetween(DateTime start, DateTime end) =>
      _transactions.where((t) => !t.date.isBefore(start) && t.date.isBefore(end)).toList();

  void restoreFromBackup({
    required List<Item> items,
    required List<StockTransaction> transactions,
    List<String> categoryOrder = const [],
  }) {
    _items
      ..clear()
      ..addAll(items);
    _transactions
      ..clear()
      ..addAll(transactions);
    _categoryOrder = categoryOrder;
    notifyListeners();
  }

  double get totalStockValue => _items
      .where((i) => i.lastUnitPrice != null)
      .fold(0.0, (sum, i) => sum + i.quantity * i.lastUnitPrice!);

  int get unpricedItemCount => _items.where((i) => i.lastUnitPrice == null).length;

  List<String> get allCategories => (_items
          .map((i) => i.category)
          .whereType<String>()
          .toSet()
          .toList()
        ..sort());

  List<String> get allSubcategories => (_items
          .map((i) => i.subcategory)
          .whereType<String>()
          .toSet()
          .toList()
        ..sort());

  List<String> get allTags =>
      (_items.expand((i) => i.tags).toSet().toList()..sort());

  List<String> get allAttributeNames => (_items
          .expand((i) => i.attributes.keys)
          .toSet()
          .toList()
        ..sort());

  List<String> allAttributeValuesFor(String name) {
    final matching = _items
        .expand((i) => i.attributes.entries)
        .where((e) => e.key.toLowerCase() == name.toLowerCase())
        .map((e) => e.value)
        .toSet();
    if (matching.isNotEmpty) return matching.toList()..sort();
    return (_items.expand((i) => i.attributes.values).toSet().toList()..sort());
  }
}
