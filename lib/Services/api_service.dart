import 'dart:convert';
import 'package:http/http.dart' as http;
import '../Models/products.dart';
import '../Models/movement.dart';
import '../Services/auth_service.dart';

class ApiService {
  // URL de API Gateway
  static const String baseUrl = 'https://0eoh8ybjn0.execute-api.us-east-1.amazonaws.com/again';

  static const bool useMockData = false;

  final AuthService _authService = AuthService();

  // Obtener headers con token de autenticación
  Future<Map<String, String>> _getHeaders() async {
    final headers = {'Content-Type': 'application/json'};

    if (!useMockData) {
      final token = await _authService.getIdToken();  // ✅ Usar ID Token
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';  // ✅ Con Bearer
      }
    }

    return headers;
  }

  // ============ PRODUCTOS ============

  // Buscar producto por código de barras
  Future<Product?> getProductByBarcode(String barcode) async {
    if (useMockData) return _mockGetProductByBarcode(barcode);

    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/products/$barcode'),
        headers: headers,
      );

      if (response.statusCode == 404) return null;
      if (response.statusCode == 200) {
        return Product.fromJson(json.decode(response.body));
      }

      throw Exception('Error: ${response.statusCode}');
    } catch (e) {
      print('Error getting product: $e');
      rethrow;
    }
  }

  // Crear nuevo producto
  Future<Product> createProduct(Product product) async {
    if (useMockData) return _mockCreateProduct(product);

    try {
      final headers = await _getHeaders();

      // 🔍 DEBUG: Ver el token
      print('🔑 Headers: $headers');
      final token = await _authService.getIdToken();  // ✅ Usar ID Token
      print('🔑 Token completo: ${token?.substring(0, 100)}...');

      final response = await http.post(
        Uri.parse('$baseUrl/products'),
        headers: headers,
        body: json.encode(product.toJson()),
      );

      print('📊 Status Code: ${response.statusCode}');
      print('📊 Response Body: ${response.body}');

      if (response.statusCode == 201) {
        return Product.fromJson(json.decode(response.body));
      }

      throw Exception('Error: ${response.statusCode}');
    } catch (e) {
      print('Error creating product: $e');
      rethrow;
    }
  }

  // Obtener todos los productos
  Future<List<Product>> getAllProducts() async {
    if (useMockData) return _mockGetAllProducts();

    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/products'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => Product.fromJson(item)).toList();
      }

      throw Exception('Error: ${response.statusCode}');
    } catch (e) {
      print('Error getting products: $e');
      rethrow;
    }
  }

  // Obtener productos con stock bajo
  Future<List<Product>> getLowStockProducts() async {
    if (useMockData) return _mockGetLowStockProducts();

    try {
      final allProducts = await getAllProducts();
      return allProducts.where((p) => p.isLowStock).toList();
    } catch (e) {
      print('Error getting low stock products: $e');
      rethrow;
    }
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
    if (useMockData) {
      return _mockRegisterMovement(
        productId: productId,
        productName: productName,
        type: type,
        quantity: quantity,
        userId: userId,
      );
    }

    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/movements'),
        headers: headers,
        body: json.encode({
          'productID': productId,
          'productName': productName,
          'type': type,
          'quantity': quantity,
          'userId': userId,
        }),
      );

      if (response.statusCode == 201) {
        return Movement.fromJson(json.decode(response.body));
      }

      throw Exception('Error: ${response.statusCode}');
    } catch (e) {
      print('Error registering movement: $e');
      rethrow;
    }
  }

  // Obtener últimos movimientos
  Future<List<Movement>> getRecentMovements({int limit = 10}) async {
    if (useMockData) return _mockGetRecentMovements(limit: limit);

    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/movements?limit=$limit'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => Movement.fromJson(item)).toList();
      }

      throw Exception('Error: ${response.statusCode}');
    } catch (e) {
      print('Error getting movements: $e');
      rethrow;
    }
  }

  // ============ DASHBOARD STATS ============

  Future<Map<String, dynamic>> getDashboardStats() async {
    if (useMockData) return _mockGetDashboardStats();

    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/stats'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }

      throw Exception('Error: ${response.statusCode}');
    } catch (e) {
      print('Error getting dashboard stats: $e');
      rethrow;
    }
  }

  // ============ MOCK DATA (para desarrollo) ============

  final List<Product> _mockProducts = [];
  final List<Movement> _mockMovements = [];

  ApiService() {
    _initializeMockData();
  }

  void _initializeMockData() {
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
        movementId: '1',
        productId: '7501234567890',
        productName: 'Toallas de baño',
        type: 'SALIDA',
        quantity: 10,
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        userId: 'user123',
      ),
      Movement(
        movementId: '2',
        productId: '7501234567891',
        productName: 'Jabones artesanales',
        type: 'ENTRADA',
        quantity: 50,
        timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
        userId: 'user123',
      ),
      Movement(
        movementId: '3',
        productId: '7501234567893',
        productName: 'Sábanas queen',
        type: 'SALIDA',
        quantity: 8,
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        userId: 'user123',
      ),
    ]);
  }

  Future<Product?> _mockGetProductByBarcode(String barcode) async {
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      return _mockProducts.firstWhere((p) => p.productId == barcode);
    } catch (e) {
      return null;
    }
  }

  Future<Product> _mockCreateProduct(Product product) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _mockProducts.add(product);
    return product;
  }

  Future<List<Product>> _mockGetAllProducts() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.from(_mockProducts);
  }

  Future<List<Product>> _mockGetLowStockProducts() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockProducts.where((p) => p.isLowStock).toList();
  }

  Future<Movement> _mockRegisterMovement({
    required String productId,
    required String productName,
    required String type,
    required int quantity,
    required String userId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final movement = Movement(
      movementId: DateTime.now().millisecondsSinceEpoch.toString(),
      productId: productId,
      productName: productName,
      type: type,
      quantity: quantity,
      timestamp: DateTime.now(),
      userId: userId,
    );

    _mockMovements.insert(0, movement);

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

  Future<List<Movement>> _mockGetRecentMovements({int limit = 10}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockMovements.take(limit).toList();
  }

  Future<Map<String, dynamic>> _mockGetDashboardStats() async {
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