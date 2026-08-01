enum StockStatus { normal, low, empty }

class Item {
  final String id;
  final String name;

  final String? category;
  final String? subcategory;

  final List<String> tags;
  final Map<String, String> attributes;

  final String unit;
  final double quantity;
  final double minQuantity;

  final int iconIndex;
  final int colorIndex;

  final String? notes;

  final bool isFavorite;

  final double? lastUnitPrice;

  final String? imagePath;

  final List<String> noteImagePaths;

  final DateTime createdAt;
  final DateTime updatedAt;

  Item({
    required this.id,
    required this.name,
    this.category,
    this.subcategory,
    this.tags = const [],
    this.attributes = const {},
    this.unit = 'pcs',
    this.quantity = 0,
    this.minQuantity = 0,
    this.iconIndex = 0,
    this.colorIndex = 0,
    this.notes,
    this.isFavorite = false,
    this.lastUnitPrice,
    this.imagePath,
    this.noteImagePaths = const [],
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  StockStatus get status {
    if (quantity <= 0) return StockStatus.empty;
    if (minQuantity > 0 && quantity <= minQuantity) return StockStatus.low;
    return StockStatus.normal;
  }

  List<String> get searchableTerms => [
        name,
        if (category != null) category!,
        if (subcategory != null) subcategory!,
        ...tags,
        ...attributes.values,
      ];

  bool matchesQuery(String query) {
    if (query.trim().isEmpty) return true;
    final q = query.toLowerCase();
    return searchableTerms.any((t) => t.toLowerCase().contains(q));
  }

  Item copyWith({
    String? name,
    String? category,
    String? subcategory,
    List<String>? tags,
    Map<String, String>? attributes,
    String? unit,
    double? quantity,
    double? minQuantity,
    int? iconIndex,
    int? colorIndex,
    String? notes,
    bool? isFavorite,
    double? lastUnitPrice,
    String? imagePath,
    List<String>? noteImagePaths,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Item(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      subcategory: subcategory ?? this.subcategory,
      tags: tags ?? this.tags,
      attributes: attributes ?? this.attributes,
      unit: unit ?? this.unit,
      quantity: quantity ?? this.quantity,
      minQuantity: minQuantity ?? this.minQuantity,
      iconIndex: iconIndex ?? this.iconIndex,
      colorIndex: colorIndex ?? this.colorIndex,
      notes: notes ?? this.notes,
      isFavorite: isFavorite ?? this.isFavorite,
      lastUnitPrice: lastUnitPrice ?? this.lastUnitPrice,
      imagePath: imagePath ?? this.imagePath,
      noteImagePaths: noteImagePaths ?? this.noteImagePaths,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
