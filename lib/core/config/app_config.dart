/// Configuración centralizada de la aplicación EDUAVI
class AppConfig {
  // Información de contacto
  static const String appName = 'EDUAVI';
  static const String appFullName = 'EDUAVI - Servicios Profesionales';
  
  // Contacto de Atención al Cliente
  static const String customerServiceWhatsApp = '59170000000'; // TODO: Actualizar con número real
  static const String customerServiceEmail = 'contacto@eduavi.com';
  static const String customerServicePhone = '+591 70000000';
  
  // Información de Pago - Cuenta Bancaria
  static const String paymentAccountName = 'EDUAVI - Servicios Profesionales';
  static const String paymentAccountNumber = '1234567890'; // TODO: Actualizar con cuenta real
  static const String paymentBankName = 'Banco Nacional de Bolivia';
  static const String paymentBankCode = 'BNB';
  
  // URLs y Enlaces
  static const String websiteUrl = 'https://eduavi.com';
  static const String privacyPolicyUrl = 'https://eduavi.com/privacy';
  static const String termsOfServiceUrl = 'https://eduavi.com/terms';
  
  // Configuración de Precios por Defecto
  static const double defaultVirtualConsultationPrice = 50.0; // BOB
  static const double defaultInPersonConsultationPrice = 70.0; // BOB
  
  // Configuración de Citas
  static const int appointmentDurationMinutes = 60;
  static const int appointmentReminderHours = 24;
  static const int appointmentCancellationMinHours = 12;
  
  // Límites y Validaciones
  static const int maxAppointmentsPerDay = 8;
  static const int minBookingAdvanceHours = 2;
  static const int maxBookingAdvanceDays = 30;
  
  // Códigos de Referencia
  static const String referencePrefix = 'EDU';
  
  // Métodos Helper
  
  /// Genera un código de referencia único
  static String generateReferenceCode() {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    return '$referencePrefix${timestamp.substring(7)}';
  }
  
  /// URL de WhatsApp con mensaje predefinido
  static String getWhatsAppUrl(String message) {
    return 'https://wa.me/$customerServiceWhatsApp?text=${Uri.encodeComponent(message)}';
  }
  
  /// Formatea el precio en BOB
  static String formatPrice(double price) {
    return '${price.toStringAsFixed(2)} BOB';
  }
  
  /// Obtiene el precio según la modalidad
  static double getPriceByModality(String modality) {
    return modality.toLowerCase() == 'virtual' 
      ? defaultVirtualConsultationPrice 
      : defaultInPersonConsultationPrice;
  }
}

/// Configuración de entorno (Desarrollo/Producción)
enum Environment {
  development,
  staging,
  production,
}

class EnvironmentConfig {
  static Environment currentEnvironment = Environment.development;
  
  static bool get isDevelopment => currentEnvironment == Environment.development;
  static bool get isStaging => currentEnvironment == Environment.staging;
  static bool get isProduction => currentEnvironment == Environment.production;
  
  // Configuraciones específicas por ambiente
  static String get apiBaseUrl {
    switch (currentEnvironment) {
      case Environment.development:
        return 'http://localhost:3000/api';
      case Environment.staging:
        return 'https://staging-api.eduavi.com';
      case Environment.production:
        return 'https://api.eduavi.com';
    }
  }
  
  static bool get enableLogging => !isProduction;
  static bool get enableCrashReporting => isProduction || isStaging;
}
