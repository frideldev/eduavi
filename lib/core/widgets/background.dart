import 'package:flutter/material.dart';
import '../theme/colors.dart';

/// Widget de fondo con gradiente personalizado de Eduavi
class EduaviBackground extends StatelessWidget {
  final Widget child;
  final bool showPattern;

  const EduaviBackground({
    Key? key,
    required this.child,
    this.showPattern = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFFFFBE6), // Amarillo muy claro
            const Color(0xFFF0F9FF), // Azul muy claro
            Colors.white.withOpacity(0.95),
          ],
          stops: const [0.0, 0.6, 1.0],
        ),
      ),
      child: Stack(
        children: [
          if (showPattern) ...[
            // Formas decorativas de fondo
            Positioned(
              top: -50,
              right: -50,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: EduaviColors.primary.withOpacity(0.1),
                ),
              ),
            ),
            Positioned(
              top: 100,
              left: -30,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(75),
                  color: EduaviColors.teal.withOpacity(0.08),
                ),
              ),
            ),
            Positioned(
              bottom: 100,
              right: -40,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(90),
                  color: EduaviColors.blue.withOpacity(0.05),
                ),
              ),
            ),
          ],
          // Contenido principal
          child,
        ],
      ),
    );
  }
}

/// Widget de fondo para pantallas de autenticación
class AuthBackground extends StatelessWidget {
  final Widget child;

  const AuthBackground({
    Key? key,
    required this.child,
  }) : super(key: key);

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
      child: Stack(
        children: [
          // Ondas decorativas superiores
          Positioned(
            top: -100,
            left: -50,
            right: -50,
            child: Container(
              height: 300,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    EduaviColors.primary.withOpacity(0.15),
                    EduaviColors.primary.withOpacity(0.05),
                    Colors.transparent,
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.elliptical(200, 100),
                  bottomRight: Radius.elliptical(200, 100),
                ),
              ),
            ),
          ),
          // Ondas decorativas inferiores
          Positioned(
            bottom: -50,
            left: -30,
            right: -30,
            child: Container(
              height: 200,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    EduaviColors.teal.withOpacity(0.1),
                    Colors.transparent,
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.elliptical(150, 80),
                  topRight: Radius.elliptical(150, 80),
                ),
              ),
            ),
          ),
          // Contenido principal
          child,
        ],
      ),
    );
  }
}
