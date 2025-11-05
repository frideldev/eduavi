# 🔑 Cómo crear tu propia API Key de Google AI (Gemini)

## Pasos para obtener tu API Key:

### 1. 🌐 Accede a Google AI Studio
- Ve a: https://aistudio.google.com/
- Inicia sesión con tu cuenta de Google

### 2. 🔧 Crear una nueva API Key
- Una vez en AI Studio, busca la opción "Get API key" en la barra lateral izquierda
- Haz clic en "Create API key"
- Selecciona un proyecto de Google Cloud existente o crea uno nuevo
- La API key se generará automáticamente

### 3. 📋 Copiar tu API Key
- Copia la API key generada
- **¡IMPORTANTE!** Guárdala en un lugar seguro, no podrás verla de nuevo

### 4. 🔧 Reemplazar en el código
Reemplaza la API key en el archivo:
```
lib/core/services/gemini_service.dart
```

Cambia esta línea:
```dart
static const String _apiKey = 'AIzaSyCcfjY4_r3MpHLPEn3pu-1RbPc_6x9x4Jw';
```

Por tu nueva API key:
```dart
static const String _apiKey = 'TU_NUEVA_API_KEY_AQUI';
```

### 5. ⚙️ Configurar límites (Opcional)
- En Google AI Studio puedes configurar límites de uso
- Establecer quotas diarias/mensuales
- Monitorear el uso de tu API

### 6. 🧪 Probar la conexión
- En el chat de EduAvi, escribe: "debug models"
- Esto listará los modelos disponibles en la consola
- Si ves la lista, tu API key funciona correctamente

## 💡 Consejos importantes:

### Seguridad:
- **NUNCA** compartas tu API key públicamente
- No la incluyas en repositorios públicos de código
- Considera usar variables de entorno en producción

### Modelos disponibles:
El servicio automáticamente intentará con estos modelos en orden:
1. `gemini-1.5-flash` (más rápido)
2. `gemini-1.5-pro` (más potente)
3. `gemini-pro` (modelo original)
4. `gemini-1.0-pro` (versión 1.0)

### Límites gratuitos:
- Google AI Studio ofrece límites generosos para uso gratuito
- 15 requests por minuto
- 1 millón de tokens por día
- Perfecto para desarrollo y pruebas

### Monitoreo:
- Puedes ver el uso de tu API en Google AI Studio
- Recibir alertas cuando te acerques a los límites
- Estadísticas detalladas de uso

## 🚨 Solución a errores comunes:

### Error "NOT_FOUND":
- La API key es incorrecta
- El modelo no existe o no está disponible
- Verificar la región de tu cuenta

### Error "PERMISSION_DENIED":
- API key no tiene permisos
- Proyecto de Google Cloud mal configurado
- Verificar facturación (si es necesaria)

### Error "QUOTA_EXCEEDED":
- Has superado los límites gratuitos
- Esperar hasta el siguiente periodo
- Considerar upgrade a plan de pago

¡Con estos pasos tendrás tu propio EduAvi Assistant funcionando perfectamente! 🎉