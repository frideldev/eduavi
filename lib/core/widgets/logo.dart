import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/colors.dart';

/// Widget para el logo de Eduavi usando PNG
class EduaviLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final Color? backgroundColor;
  final bool isCircular;
  final double? width;
  final double? height;

  const EduaviLogo({
    Key? key,
    this.size = 120,
    this.showText = false,
    this.backgroundColor,
    this.isCircular = true,
    this.width,
    this.height,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final containerWidth = width ?? size;
    final containerHeight = height ?? size;

    return Container(
      width: containerWidth,
      height: containerHeight,
      decoration: BoxDecoration(
        shape: isCircular ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircular ? null : BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: EduaviColors.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: isCircular
          ? ClipOval(
              child: Image.asset(
                'assets/images/logo.png',
                width: containerWidth,
                height: containerHeight,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _buildFallback(containerWidth, containerHeight);
                },
              ),
            )
          : ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'assets/images/logo.png',
                width: containerWidth,
                height: containerHeight,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return _buildFallback(containerWidth, containerHeight);
                },
              ),
            ),
    );
  }

  Widget _buildFallback(double containerWidth, double containerHeight) {
    return Container(
      width: containerWidth,
      height: containerHeight,
      decoration: BoxDecoration(
        color: backgroundColor ?? EduaviColors.primary,
        shape: isCircular ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircular ? null : BorderRadius.circular(20),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Círculos concéntricos como fallback
          ...List.generate(4, (index) {
            final radius = (size * 0.4) - (index * size * 0.08);
            return Container(
              width: radius,
              height: radius,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: size * 0.02,
                ),
              ),
            );
          }),
          // Punto central
          Container(
            width: size * 0.08,
            height: size * 0.08,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
          // Elemento decorativo
          Positioned(
            top: size * 0.15,
            right: size * 0.2,
            child: Container(
              width: size * 0.04,
              height: size * 0.04,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget para el isotipo de Eduavi (solo el símbolo)
class EduaviIsotype extends StatelessWidget {
  final double size;
  final Color? color;

  const EduaviIsotype({
    Key? key,
    this.size = 80,
    this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color ?? EduaviColors.primary,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(size * 0.5),
          topRight: Radius.circular(size * 0.1),
          bottomLeft: Radius.circular(size * 0.5),
          bottomRight: Radius.circular(size * 0.5),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Círculos concéntricos
          ...List.generate(3, (index) {
            final radius = (size * 0.4) - (index * size * 0.1);
            return Container(
              width: radius,
              height: radius,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: size * 0.015,
                ),
              ),
            );
          }),
          // Punto central
          Container(
            width: size * 0.06,
            height: size * 0.06,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget para el texto del logo de Eduavi con Poppins
class EduaviLogoText extends StatelessWidget {
  final double fontSize;
  final Color? color;
  final bool showSlogan;

  const EduaviLogoText({
    Key? key,
    this.fontSize = 32, // Tamaño más grande por defecto
    this.color,
    this.showSlogan = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'eduavi',
          style: GoogleFonts.poppins(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: color ?? EduaviColors.buttonPrimary,
            letterSpacing: 0.5,
          ),
        ),
        if (showSlogan) ...[
          const SizedBox(height: 4),
          Text(
            'orientar, facilitar y conectar',
            style: GoogleFonts.poppins(
              fontSize: fontSize * 0.35,
              fontWeight: FontWeight.w400,
              color: (color ?? EduaviColors.buttonPrimary).withOpacity(0.8),
              letterSpacing: 0.3,
            ),
          ),
        ],
      ],
    );
  }
}

/// Widget combinado logo + texto
class EduaviFullLogo extends StatelessWidget {
  final double logoSize;
  final double textSize;
  final bool showSlogan;
  final MainAxisAlignment alignment;

  const EduaviFullLogo({
    Key? key,
    this.logoSize = 80,
    this.textSize = 32, // Tamaño más grande por defecto
    this.showSlogan = true,
    this.alignment = MainAxisAlignment.center,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: alignment,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        EduaviIsotype(size: logoSize),
        const SizedBox(width: 16),
        EduaviLogoText(
          fontSize: textSize,
          showSlogan: showSlogan,
        ),
      ],
    );
  }
}
