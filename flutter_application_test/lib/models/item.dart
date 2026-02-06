/// Model untuk Item/Barang di Gudang
class Item {
  final String? id;
  final String name;
  final int stock;
  final String unit;                    // "pcs", "liter", "box", etc
  final int? minStock;                  // Alert jika stock < minStock
  final DateTime createdAt;
  final DateTime updatedAt;

  Item({
    this.id,
    required this.name,
    required this.stock,
    required this.unit,
    this.minStock,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Convert dari JSON (Firebase nanti)
  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'] as String?,
      name: json['name'] as String,
      stock: json['stock'] as int,
      unit: json['unit'] as String,
      minStock: json['minStock'] as int?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  /// Convert ke JSON (untuk database)
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'stock': stock,
      'unit': unit,
      'minStock': minStock,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Check apakah stok kurang dari minimum
  bool isLowStock() => minStock != null && stock < minStock!;

  @override
  String toString() => 'Item(name: $name, stock: $stock $unit)';
}
