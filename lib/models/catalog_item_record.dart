enum CatalogItemType { product, service }

class CatalogItemRecord {
  final String id;
  final CatalogItemType type;
  final String name;
  final double price;
  final String description;
  final String unit;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? imagePath;

  const CatalogItemRecord({
    required this.id,
    required this.type,
    required this.name,
    required this.price,
    required this.description,
    required this.unit,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.imagePath,
  });

  CatalogItemRecord copyWith({
    CatalogItemType? type,
    String? name,
    double? price,
    String? description,
    String? unit,
    bool? isActive,
    DateTime? updatedAt,
    String? imagePath,
    bool clearImagePath = false,
  }) {
    return CatalogItemRecord(
      id: id,
      type: type ?? this.type,
      name: name ?? this.name,
      price: price ?? this.price,
      description: description ?? this.description,
      unit: unit ?? this.unit,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      imagePath: clearImagePath ? null : imagePath ?? this.imagePath,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'name': name,
    'price': price,
    'description': description,
    'unit': unit,
    'isActive': isActive,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'imagePath': imagePath,
  };

  factory CatalogItemRecord.fromJson(Map<String, dynamic> json) {
    final createdAt = DateTime.tryParse(json['createdAt'] as String? ?? '');
    final updatedAt = DateTime.tryParse(json['updatedAt'] as String? ?? '');

    return CatalogItemRecord(
      id: json['id'] as String? ?? '',
      type: _typeFromJson(json['type'] as String?),
      name: json['name'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      description: json['description'] as String? ?? '',
      unit: json['unit'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? true,
      createdAt: createdAt ?? DateTime.now(),
      updatedAt: updatedAt ?? createdAt ?? DateTime.now(),
      imagePath: json['imagePath'] as String?,
    );
  }

  static CatalogItemType _typeFromJson(String? value) {
    return switch (value) {
      'service' => CatalogItemType.service,
      _ => CatalogItemType.product,
    };
  }
}
