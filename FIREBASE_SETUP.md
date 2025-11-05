# 🔥 Configuración de Firebase Authentication

## 📋 Pasos para configurar Firebase

### 1. Crear/Configurar Proyecto en Firebase Console

1. Ve a [Firebase Console](https://console.firebase.google.com/)
2. Crear nuevo proyecto o seleccionar existente: **"eduavi-mobile"**
3. Habilitar Google Analytics (opcional pero recomendado)

### 2. Configurar Authentication

1. En el menú lateral, ir a **"Authentication"**
2. Ir a la pestaña **"Sign-in method"**
3. **Habilitar "Email/Password"**:
   - Hacer clic en "Email/Password"
   - Activar el primer interruptor (Email/Password)
   - Guardar cambios
4. **Habilitar "Google"**:
   - Hacer clic en "Google"
   - Activar el interruptor
   - Configurar nombre del proyecto y email de soporte
   - Guardar cambios
   - **IMPORTANTE**: Anotar el **Web client ID** que aparece

### 3. Configurar Android App

1. En **"Project Settings"** (icono de engranaje)
2. Ir a la pestaña **"Your apps"**
3. Hacer clic en **"Add app"** → **Android**
4. Configurar:
   - **Package name**: `com.eduavi.eduavimobile`
   - **App nickname**: "Eduavi Mobile"
   - **Debug signing certificate SHA-1** (opcional por ahora)
5. **Descargar `google-services.json`**
6. **Colocar el archivo en**: `android/app/google-services.json`

### 4. Configurar Web Client ID para Google Sign-In

Una vez tengas el **Web client ID** de Google Sign-In:

1. Abrir `lib/core/services/auth_service.dart`
2. Reemplazar esta línea:
   ```dart
   static final GoogleSignIn _googleSignIn = GoogleSignIn(
     // Se configurará después con el Web Client ID
     scopes: ['email'],
   );
   ```
   
   Por:
   ```dart
   static final GoogleSignIn _googleSignIn = GoogleSignIn(
     serverClientId: 'TU_WEB_CLIENT_ID_AQUI', // Pegar aquí el Web Client ID
     scopes: ['email'],
   );
   ```

### 5. Generar firebase_options.dart

1. Instalar Firebase CLI: `npm install -g firebase-tools`
2. Login: `firebase login`
3. En la raíz del proyecto Flutter, ejecutar:
   ```bash
   flutter pub global activate flutterfire_cli
   flutterfire configure --project=eduavi-mobile
   ```
4. Esto generará automáticamente `lib/firebase_options.dart`

### 6. Actualizar main.dart

Una vez generado `firebase_options.dart`, actualizar el import en `lib/main.dart`:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // ← Agregar esta línea

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar Firebase con opciones generadas
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform, // ← Actualizar esta línea
  );
  
  // ... resto del código
}
```

## 📤 Archivos Necesarios

Por favor proporciona estos archivos/información:

### 1. google-services.json
Descargar desde Firebase Console y colocar en `android/app/google-services.json`

### 2. Web Client ID
Copiar desde Firebase Console → Authentication → Sign-in method → Google
Ejemplo: `123456789-abcdefg.apps.googleusercontent.com`

### 3. Confirmación
Confirma que habilitaste:
- ✅ Email/Password authentication
- ✅ Google authentication
- ✅ Descargaste google-services.json
- ✅ Tienes el Web Client ID

## 🚀 Estado Actual

✅ **Código Flutter**: Completamente implementado
- Servicio de autenticación (`AuthService`)
- Provider de estado (`AuthProvider`)
- UI actualizada (Login/Register screens)
- Navegación automática (`AuthWrapper`)
- Pantalla principal (`HomeScreen`)

✅ **Configuración Android**: Lista
- gradle files actualizados
- dependencias agregadas
- plugins configurados

⏳ **Pendiente**: Configuración Firebase Console + archivos de configuración

## 🔧 Funcionalidades Implementadas

- **Registro con Email/Contraseña**: Incluye validación y verificación por email
- **Login con Email/Contraseña**: Con manejo de errores
- **Google Sign-In**: Listo para funcionar con Web Client ID
- **Recuperación de contraseña**: Por email
- **Navegación automática**: Splash → Auth → Home según estado
- **Manejo de estados**: Loading, errores, éxito
- **UI consistente**: Con branding Eduavi

## 🏃‍♂️ Próximos Pasos

1. **Tú**: Configurar Firebase Console y proporcionar archivos
2. **Nosotros**: Integrar archivos y probar funcionamiento
3. **Resultado**: App completamente funcional con autenticación

## 📱 Testing

Una vez configurado, podrás:
- Registrar usuarios con email/contraseña
- Iniciar sesión con email/contraseña  
- Iniciar sesión con Google
- Recuperar contraseña por email
- Ver pantalla principal autenticada
- Cerrar sesión

¿Tienes alguna pregunta sobre estos pasos?