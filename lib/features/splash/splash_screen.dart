import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/background.dart';
import '../auth/auth_wrapper.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // Configurar animaciones con duración más corta
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500), // Reducido de 2000
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.5, curve: Curves.easeInOut), // Más rápido
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.95, // Menos escala para animación más sutil
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.1, 0.6, curve: Curves.easeOut), // Suavizado
    ));

    // Iniciar animación inmediatamente
    _startSplashSequence();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _startSplashSequence() async {
    // Iniciar animación inmediatamente
    _animationController.forward();

    // Esperar 2 segundos (reducido de 3) para la transición
    await Future.delayed(const Duration(milliseconds: 2000));

    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const AuthWrapper(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 400), // Más rápido
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent, // Permite ver el fondo nativo
      body: AuthBackground(
        child: SafeArea(
          child: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(flex: 2),

                    // Isotipo circular con efecto amarillo
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: ScaleTransition(
                        scale: _scaleAnimation,
                        child: Container(
                          width: 140, // Ligeramente más pequeño
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: EduaviColors.primary.withOpacity(0.25),
                                blurRadius: 20,
                                offset: const Offset(0, 6),
                              ),
                              BoxShadow(
                                color: EduaviColors.primary.withOpacity(0.1),
                                blurRadius: 40,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/images/eduavi_isotipo.png',
                              width: 140,
                              height: 140,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Texto "eduavi" con animación
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Text(
                        'eduavi',
                        style:
                            Theme.of(context).textTheme.headlineLarge?.copyWith(
                                  color: EduaviColors.buttonPrimary,
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Slogan con animación suave
                    FadeTransition(
                      opacity: Animation.fromValueListenable(
                        _animationController,
                        transformer: (value) =>
                            value > 0.3 ? (value - 0.3) / 0.7 : 0.0,
                      ),
                      child: Text(
                        'orientar, facilitar y conectar',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: EduaviColors.textSecondary,
                              fontSize: 15,
                              letterSpacing: 0.5,
                            ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    const Spacer(flex: 2),

                    // Indicador de carga
                    FadeTransition(
                      opacity: Animation.fromValueListenable(
                        _animationController,
                        transformer: (value) =>
                            value > 0.5 ? (value - 0.5) / 0.5 : 0.0,
                      ),
                      child: const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                              EduaviColors.primary),
                          strokeWidth: 2.5,
                        ),
                      ),
                    ),

                    const SizedBox(height: 60),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Widget para mostrar el splash screen nativo de Android
class AndroidSplashScreen extends StatelessWidget {
  const AndroidSplashScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFFAE6), // Amarillo muy suave
            Color(0xFFF8FAFC), // Blanco azulado
            Colors.white,
          ],
          stops: [0.0, 0.4, 1.0],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Isotipo circular con fondo amarillo
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: EduaviColors.primary.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                  BoxShadow(
                    color: EduaviColors.primary.withOpacity(0.1),
                    blurRadius: 40,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/eduavi_isotipo.png',
                  width: 120,
                  height: 120,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Texto eduavi
            Text(
              'eduavi',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: EduaviColors.buttonPrimary,
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
