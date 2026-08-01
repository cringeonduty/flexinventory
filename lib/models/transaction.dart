class TransactionEntry {
  final String itemId;
  final String itemName;
  final double quantity;
  final String unit;

  const TransactionEntry({
    required this.itemId,
    required this.itemName,
    required this.quantity,
    required this.unit,
  });
}

class StockTransaction {
  final String id;
  final DateTime date;
  final String? note;
  final List<TransactionEntry> entries;

  const StockTransaction({
    required this.id,
    required this.date,
    this.note,
    this.entries = const [],
  });

  bool get isEmptyLog => entries.isEmpty;
}
