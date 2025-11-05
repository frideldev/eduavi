import 'package:flutter/material.dart';

/// Colores de marca de Eduavi
class EduaviColors {
  // Color primario - Amarillo Eduavi
  static const Color primary = Color(0xFFFFD618);
  static const Color primaryWithOpacity =
      Color(0x54FFD618); // 33% transparencia

  // Colores secundarios
  static const Color teal = Color(0xFF009E88);
  static const Color blue = Color(0xFF004F9F);
  static const Color red = Color(0xFF9E0A00);

  // Variaciones del color primario
  static const Color primaryLight = Color(0xFFFFE658);
  static const Color primaryDark = Color(0xFFE6C116);

  // Colores de texto
  static const Color textPrimary = Color(0xFF2D3748);
  static const Color textSecondary = Color(0xFF718096);
  static const Color textLight = Color(0xFFA0AEC0);
  static const Color textOnPrimary = Color(0xFF1A202C);

  // Colores de background
  static const Color background = Color(0xFFF7FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFF9F9F9);

  // Colores de estado
  static const Color success = Color(0xFF48BB78);
  static const Color warning = Color(0xFFED8936);
  static const Color error = Color(0xFFE53E3E);
  static const Color info = Color(0xFF3182CE);

  // Colores de gradiente para el fondo
  static const List<Color> backgroundGradient = [
    Color(0xFFFFFBE6), // Amarillo muy claro
    Color(0xFFE6F7FF), // Azul muy claro
    Color(0xFFF0FDF4), // Verde muy claro
  ];

  // Colores neutros
  static const Color grey50 = Color(0xFFF9FAFB);
  static const Color grey100 = Color(0xFFF3F4F6);
  static const Color grey200 = Color(0xFFE5E7EB);
  static const Color grey300 = Color(0xFFD1D5DB);
  static const Color grey400 = Color(0xFF9CA3AF);
  static const Color grey500 = Color(0xFF6B7280);
  static const Color grey600 = Color(0xFF4B5563);
  static const Color grey700 = Color(0xFF374151);
  static const Color grey800 = Color(0xFF1F2937);
  static const Color grey900 = Color(0xFF111827);

  // Colores de input
  static const Color inputBackground = Color(0xFFF8F9FA);
  static const Color inputBorder = Color(0xFFE2E8F0);
  static const Color inputBorderFocused = Color(0xFF004F9F);

  // Colores de botones
  static const Color buttonPrimary = Color(0xFF004F9F);
  static const Color buttonSecondary = Color(0xFF009E88);
  static const Color buttonDisabled = Color(0xFFE2E8F0);

  // Método para obtener color con opacidad
  static Color withOpacity(Color color, double opacity) {
    return color.withOpacity(opacity);
  }
}

/// Extensión para facilitar el uso de colores
extension EduaviColorsExtension on Color {
  /// Retorna el color con 33% de opacidad
  Color get withBrandOpacity => withOpacity(0.33);

  /// Retorna una versión más clara del color
  Color get lighter => Color.lerp(this, Colors.white, 0.3) ?? this;

  /// Retorna una versión más oscura del color
  Color get darker => Color.lerp(this, Colors.black, 0.3) ?? this;
}
