import 'dart:convert';
import 'package:http/http.dart' as http;
import '../Models/products.dart';
import '../Models/movement.dart';
import 'package:uuid/uuid.dart';

class ApiService {
  // TODO: Reemplazar con tu API Gateway URL cuando configures AWS
  static const String baseUrl = 'https://your-api-gateway-url.amazonaws.com/prod';

  final uuid = const Uuid();

  // Por ahora usaremos datos mock locales
  // Cuando configures AWS, estas funciones harán peticiones HTTP reales
  final List<Product> _mockProducts = [];
  final List<Movement> _mockMovements = [];

  ApiService() {
    _initializeMockData();
  }

  void _initializeMockData() {
    // Datos de ejemplo
    _mockProducts.addAll([
      Product(
        productId: '7501234567890',
        name: 'Toallas de baño premium',
        category: 'Blancos',
        currentStock: 5,
        minStock: 20,
        unit: 'Piezas',
        location: 'Almacén A',
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
      ),
      Product(
        productId: '7501234567891',
        name: 'Jabones artesanales',
        category: 'Amenidades',
        currentStock: 8,
        minStock: 30,
        unit: 'Cajas',
        location: 'Almacén B',
        createdAt: DateTime.now().subtract(const Duration(days: 25)),
      ),
      Product(
        productId: '7501234567892',
        name: 'Shampoo 50ml',
        category: 'Amenidades',
        currentStock: 15,
        minStock: 50,
        unit: 'Unidades',
        location: 'Almacén B',
        createdAt: DateTime.now().subtract(const Duration(days: 20)),
      ),
      Product(
        productId: '7501234567893',
        name: 'Sábanas queen',
        category: 'Blancos',
        currentStock: 3,
        minStock: 15,
        unit: 'Juegos',
        location: 'Almacén A',
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
      ),
    ]);

    _mockMovements.addAll([
      Movement(
        movementId: uuid.v4(),
        productId: '7501234567890',
        productName: 'Toallas de baño',
        type: 'SALIDA',
        quantity: 10,
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        userId: 'user123',
      ),
      Movement(
        movementId: uuid.v4(),
        productId: '7501234567891',
        productName: 'Jabones artesanales',
        type: 'ENTRADA',
        quantity: 50,
        timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
        userId: 'user123',
      ),
      Movement(
        movementId: uuid.v4(),
        productId: '7501234567893',
        productName: 'Sábanas queen',
        type: 'SALIDA',
        quantity: 8,
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        userId: 'user123',
      ),
    ]);
  }

  // ============ PRODUCTOS ============

  // Buscar producto por código de barras
  Future<Product?> getProductByBarcode(String barcode) async {
    // TODO: Cuando tengas AWS configurado:
    // final response = await http.get(Uri.parse('$baseUrl/products/$barcode'));
    // if (response.statusCode == 200) {
    //   return Product.fromJson(json.decode(response.body));
    // }
    // return null;

    // Mock:
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      return _mockProducts.firstWhere((p) => p.productId == barcode);
    } catch (e) {
      return null;
    }
  }

  // Crear nuevo producto
  Future<Product> createProduct(Product product) async {
    // TODO: Cuando tengas AWS:
    // final response = await http.post(
    //   Uri.parse('$baseUrl/products'),
    //   headers: {'Content-Type': 'application/json'},
    //   body: json.encode(product.toJson()),
    // );
    // return Product.fromJson(json.decode(response.body));

    // Mock:
    await Future.delayed(const Duration(milliseconds: 500));
    _mockProducts.add(product);
    return product;
  }

  // Obtener todos los productos
  Future<List<Product>> getAllProducts() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.from(_mockProducts);
  }

  // Obtener productos con stock bajo
  Future<List<Product>> getLowStockProducts() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockProducts.where((p) => p.isLowStock).toList();
  }

  // ============ MOVIMIENTOS ============

  // Registrar entrada o salida
  Future<Movement> registerMovement({
    required String productId,
    required String productName,
    required String type,
    required int quantity,
    required String userId,
  }) async {
    // TODO: Cuando tengas AWS:
    // final response = await http.post(
    //   Uri.parse('$baseUrl/movements'),
    //   headers: {'Content-Type': 'application/json'},
    //   body: json.encode({...}),
    // );

    // Mock:
    await Future.delayed(const Duration(milliseconds: 500));

    final movement = Movement(
      movementId: uuid.v4(),
      productId: productId,
      productName: productName,
      type: type,
      quantity: quantity,
      timestamp: DateTime.now(),
      userId: userId,
    );

    _mockMovements.insert(0, movement);

    // Actualizar el stock del producto
    final productIndex = _mockProducts.indexWhere((p) => p.productId == productId);
    if (productIndex != -1) {
      final product = _mockProducts[productIndex];
      final newStock = type == 'ENTRADA'
          ? product.currentStock + quantity
          : product.currentStock - quantity;

      _mockProducts[productIndex] = product.copyWith(currentStock: newStock);
    }

    return movement;
  }

  // Obtener últimos movimientos
  Future<List<Movement>> getRecentMovements({int limit = 10}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockMovements.take(limit).toList();
  }

  // ============ DASHBOARD STATS ============

  Future<Map<String, dynamic>> getDashboardStats() async {
    await Future.delayed(const Duration(milliseconds: 300));

    final lowStockCount = _mockProducts.where((p) => p.isLowStock).length;
    final todayMovements = _mockMovements.where((m) {
      return m.timestamp.isAfter(
          DateTime.now().subtract(const Duration(hours: 24))
      );
    }).length;

    return {
      'totalProducts': _mockProducts.length,
      'lowStockProducts': lowStockCount,
      'todayMovements': todayMovements,
    };
  }
}