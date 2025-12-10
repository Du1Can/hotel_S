class Product {
  final String productId; // Código de barras
  final String name;
  final String category;
  final int currentStock;
  final int minStock;
  final String unit;
  final String location;
  final DateTime createdAt;

  Product({
    required this.productId,
    required this.name,
    required this.category,
    required this.currentStock,
    required this.minStock,
    required this.unit,
    required this.location,
    required this.createdAt,
  });

  // Calcular porcentaje de stock
  double get stockPercentage {
    if (minStock == 0) return 100.0;
    return (currentStock / minStock * 100).clamp(0, 100);
  }

  // Verificar si está por agotarse
  bool get isLowStock => currentStock <= minStock;

  // Nivel de alerta (para el color del indicador)
  String get alertLevel {
    final percentage = stockPercentage;
    if (percentage <= 25) return 'critical';
    if (percentage <= 50) return 'warning';
    return 'normal';
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      productId: json['productID'] ?? json['productId'] ?? '',  // ✅ CAMBIO: Buscar productID primero
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      currentStock: json['currentStock'] ?? 0,
      minStock: json['minStock'] ?? 0,
      unit: json['unit'] ?? '',
      location: json['location'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productID': productId,  // ✅ CAMBIO: Enviar como productID (mayúscula)
      'name': name,
      'category': category,
      'currentStock': currentStock,
      'minStock': minStock,
      'unit': unit,
      'location': location,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  Product copyWith({
    String? productId,
    String? name,
    String? category,
    int? currentStock,
    int? minStock,
    String? unit,
    String? location,
    DateTime? createdAt,
  }) {
    return Product(
      productId: productId ?? this.productId,
      name: name ?? this.name,
      category: category ?? this.category,
      currentStock: currentStock ?? this.currentStock,
      minStock: minStock ?? this.minStock,
      unit: unit ?? this.unit,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}