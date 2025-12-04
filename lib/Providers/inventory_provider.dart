import 'package:flutter/foundation.dart';
import '../Models/products.dart';
import '../Models/movement.dart';
import '../Services/api_service.dart';

class InventoryProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Product> _products = [];
  List<Movement> _recentMovements = [];
  Map<String, dynamic> _dashboardStats = {};

  bool _isLoading = false;
  String? _error;

  // Getters
  List<Product> get products => _products;
  List<Movement> get recentMovements => _recentMovements;
  Map<String, dynamic> get dashboardStats => _dashboardStats;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Product> get lowStockProducts =>
      _products.where((p) => p.isLowStock).toList();

  // ============ INICIALIZACIÓN ============

  Future<void> loadDashboardData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final stats = await _apiService.getDashboardStats();
      final movements = await _apiService.getRecentMovements(limit: 5);

      _dashboardStats = stats;
      _recentMovements = movements;

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Error al cargar datos: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // ============ PRODUCTOS ============

  Future<Product?> searchProductByBarcode(String barcode) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final product = await _apiService.getProductByBarcode(barcode);
      _isLoading = false;
      notifyListeners();
      return product;
    } catch (e) {
      _error = 'Error al buscar producto: $e';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> createNewProduct(Product product) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _apiService.createProduct(product);
      _products.add(product);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Error al crear producto: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> loadAllProducts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _products = await _apiService.getAllProducts();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Error al cargar productos: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadLowStockProducts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _products = await _apiService.getLowStockProducts();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Error al cargar productos: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // ============ MOVIMIENTOS ============

  Future<bool> registerEntry({
    required String productId,
    required String productName,
    required int quantity,
  }) async {
    return await _registerMovement(
      productId: productId,
      productName: productName,
      type: 'ENTRADA',
      quantity: quantity,
    );
  }

  Future<bool> registerExit({
    required String productId,
    required String productName,
    required int quantity,
  }) async {
    return await _registerMovement(
      productId: productId,
      productName: productName,
      type: 'SALIDA',
      quantity: quantity,
    );
  }

  Future<bool> _registerMovement({
    required String productId,
    required String productName,
    required String type,
    required int quantity,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final movement = await _apiService.registerMovement(
        productId: productId,
        productName: productName,
        type: type,
        quantity: quantity,
        userId: 'current_user', // TODO: Obtener del AuthProvider
      );

      _recentMovements.insert(0, movement);

      // Actualizar el producto en la lista local
      final productIndex = _products.indexWhere((p) => p.productId == productId);
      if (productIndex != -1) {
        final product = _products[productIndex];
        final newStock = type == 'ENTRADA'
            ? product.currentStock + quantity
            : product.currentStock - quantity;

        _products[productIndex] = product.copyWith(currentStock: newStock);
      }

      _isLoading = false;
      notifyListeners();

      // Recargar estadísticas del dashboard
      loadDashboardData();

      return true;
    } catch (e) {
      _error = 'Error al registrar movimiento: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> loadAllMovements() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _recentMovements = await _apiService.getRecentMovements(limit: 100); // Cargar más movimientos
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Error al cargar movimientos: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}