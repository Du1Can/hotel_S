class Movement {
  final String movementId;
  final String productId;
  final String productName;
  final String type;
  final int quantity;
  final DateTime timestamp;
  final String userId;

  Movement({
    required this.movementId,
    required this.productId,
    required this.productName,
    required this.type,
    required this.quantity,
    required this.timestamp,
    required this.userId,
  });

  bool get isEntry => type == 'ENTRADA';
  bool get isExit => type == 'SALIDA';

  String get timeAgo {
    final difference = DateTime.now().difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Justo ahora';
    } else if (difference.inMinutes < 60) {
      return 'Hace ${difference.inMinutes} min';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return 'Hace ${hours} hora${hours > 1 ? 's' : ''}';
    } else {
      final days = difference.inDays;
      return 'Hace ${days} día${days > 1 ? 's' : ''}';
    }
  }

  factory Movement.fromJson(Map<String, dynamic> json) {
    return Movement(
      movementId: json['movementID'] ?? json['movementId'] ?? '',  // ✅ CAMBIO: Buscar ambos
      productId: json['productID'] ?? json['productId'] ?? '',      // ✅ CAMBIO: Buscar ambos
      productName: json['productName'] ?? '',
      type: json['type'] ?? '',
      quantity: json['quantity'] ?? 0,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      userId: json['userId'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'movementID': movementId,    // ✅ CAMBIO: Mayúscula
      'productID': productId,      // ✅ CAMBIO: Mayúscula
      'productName': productName,
      'type': type,
      'quantity': quantity,
      'timestamp': timestamp.toIso8601String(),
      'userId': userId,
    };
  }
}