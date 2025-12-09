import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hotel_sinahi/utils/themes/theme.dart';

import '../Services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoOpacityAnimation;
  late Animation<double> _textAnimation;
  late Animation<double> _securityTextAnimation;
  final _authService = AuthService();

  @override
  void initState() {
    super.initState();

    // Proteger llamadas a SystemChrome en try/catch
    try {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
    } catch (e) {
      debugPrint('SystemChrome.setEnabledSystemUIMode error: $e');
    }

    _controller = AnimationController(
      duration: const Duration(milliseconds: 3500),
      vsync: this,
    );

    // Animación para la escala del logo
    _logoScaleAnimation = Tween<double>(begin: 0.2, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.elasticOut),
      ),
    );

    // Animación para la opacidad del logo
    _logoOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.3, curve: Curves.easeIn),
      ),
    );

    // Animación para el texto INVENTARIO
    _textAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.5, 0.7, curve: Curves.easeInOut),
      ),
    );

    // Animación para el texto Hotel Sinahí
    _securityTextAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.6, 0.8, curve: Curves.easeInOut),
      ),
    );

    _controller.forward();

    // Navegar después de verificar autenticación
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    // Esperar a que termine la animación
    await Future.delayed(const Duration(milliseconds: 4000));

    try {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    } catch (e) {
      debugPrint('SystemChrome restore error: $e');
    }

    if (!mounted) return;

    try {
      Navigator.of(context).pushReplacementNamed('/login');
      /*// Verificar si hay sesión activa
      final isLoggedIn = await _authService.isLoggedIn();

      if (isLoggedIn) {
        // Si hay sesión, ir al dashboard
        Navigator.of(context).pushReplacementNamed('/dashboard');
      } else {
        // Si no hay sesión, ir al login
        Navigator.of(context).pushReplacementNamed('/login');
      }*/
    } catch (e, st) {
      debugPrint('Navigation error from Splash: $e\n$st');
      // En caso de error, ir al login por seguridad
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/login');
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    try {
      final size = MediaQuery.of(context).size;

      return Scaffold(
        backgroundColor: AppColors.beigeLight,
        body: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 2),

                  // Logo que se escala
                  FadeTransition(
                    opacity: _logoOpacityAnimation,
                    child: ScaleTransition(
                      scale: _logoScaleAnimation,
                      child: Container(
                        width: size.width * 0.5,
                        height: size.width * 0.5,
                        decoration: BoxDecoration(
                          color: AppColors.greenDark,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.greenDark.withOpacity(0.3),
                              blurRadius: 30,
                              spreadRadius: 10,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.landscape,
                          color: AppColors.white,
                          size: 100,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: size.height * 0.05),

                  // Texto INVENTARIO
                  FadeTransition(
                    opacity: _textAnimation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.5),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(
                          parent: _controller,
                          curve: const Interval(0.5, 0.7, curve: Curves.easeOut),
                        ),
                      ),
                      child: Text(
                        "INVENTARIO",
                        style: GoogleFonts.poppins(
                          fontSize: 38,
                          fontWeight: FontWeight.bold,
                          color: AppColors.greenDark,
                          letterSpacing: 6.0,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Texto Hotel Sinahí
                  FadeTransition(
                    opacity: _securityTextAnimation,
                    child: Text(
                      "Hotel Sinahí",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.greenSoft,
                        letterSpacing: 2.0,
                      ),
                    ),
                  ),

                  const Spacer(flex: 2),

                  // Indicador de carga
                  Padding(
                    padding: const EdgeInsets.only(bottom: 40),
                    child: SizedBox(
                      width: 30,
                      height: 30,
                      child: CircularProgressIndicator(
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.greenDark,
                        ),
                        strokeWidth: 2.5,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    } catch (e, st) {
      debugPrint('Error en Splash.build: $e\n$st');
      return Scaffold(
        appBar: AppBar(title: const Text('Error en Splash')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 56, color: Colors.red),
              const SizedBox(height: 12),
              Text('Error en Splash: $e', textAlign: TextAlign.center),
              const SizedBox(height: 8),
              const Text('Revisa la consola para el stacktrace.'),
            ],
          ),
        ),
      );
    }
  }
}