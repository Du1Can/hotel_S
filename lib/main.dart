import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hotel_sinahi/utils/themes/theme.dart';
import 'Pages/ListaProducts.dart';
import 'Pages/all_movements.dart';
import 'Pages/profile.dart';
import 'Pages/register.dart';
import 'Providers/inventory_provider.dart';
import 'Pages/splash.dart';
import 'Pages/login.dart';
import 'Pages/dashboard.dart';
import 'Pages/scanner.dart';
import 'Pages/product_detail.dart';
import 'Pages/new_product.dart';
import 'Pages/low_stock.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => InventoryProvider()),
      ],
      child: MaterialApp(
        title: 'Monte Sinahí - Inventario',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: '/splash',
        routes: {
          '/splash': (context) => const SplashScreen(),
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/dashboard': (context) => const DashboardScreen(),
          '/scanner': (context) => const ScannerScreen(),
          '/product-detail': (context) => const ProductDetailScreen(),
          '/new-product': (context) => const NewProductScreen(),
          '/low-stock': (context) => const LowStockScreen(),
          '/all-movements': (context) => const AllMovementsScreen(),
          '/products-list': (context) => const ProductsListScreen(),
          '/profile': (context) => const ProfileScreen(),
        },
      ),
    );
  }
}