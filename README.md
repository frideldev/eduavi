# EduaviMobile

Una aplicación Flutter configurada para cumplir con las políticas más recientes de Google Play Store.

## 🚀 Configuración Completada

Este proyecto ha sido configurado con las siguientes características:

### ✅ Cumplimiento con Google Play Store 2024
- **Target SDK 36** (Android 15)
- **Min SDK 23** (Android 6.0)
- Políticas de backup y extracción de datos configuradas
- Configuración de seguridad de red
- Soporte para notificaciones (Android 13+)
- Configuración de servicios en primer plano

### ✅ Optimizaciones de Rendimiento
- R8 full mode habilitado
- Proguard configurado para releases
- MultiDex habilitado
- Build cache y compilación paralela
- Shrinking de recursos habilitado

### ✅ Configuración de Desarrollo
- Soporte completo para emuladores Android
- Perfiles de depuración, release y profile
- Scripts de build automatizados

## 🛠️ Requisitos del Sistema

- Flutter SDK >=3.16.0
- Dart SDK >=3.0.0
- Android Studio con SDK Tools
- JDK 17 o superior

## 📱 Ejecutar en Emulador

```bash
# Verificar dispositivos disponibles
flutter devices

# Ejecutar en modo debug
flutter run -d emulator-5554

# Ejecutar en modo release
flutter run --release -d emulator-5554
```

## 🏗️ Compilar para Producción

### APK Universal
```bash
flutter build apk --release
```

### App Bundle (Recomendado para Google Play)
```bash
flutter build appbundle --release
```

### Script Automatizado
```bash
./build_release.sh
```

## 📂 Estructura del Proyecto

```
android/
├── app/
│   ├── build.gradle.kts          # Configuración de build
│   ├── proguard-rules.pro        # Reglas de ofuscación
│   └── src/main/
│       ├── AndroidManifest.xml   # Configuración de la app
│       ├── kotlin/               # Código nativo Android
│       └── res/xml/              # Configuraciones XML
│           ├── backup_rules.xml
│           ├── data_extraction_rules.xml
│           └── network_security_config.xml
├── build.gradle.kts              # Configuración del proyecto
└── gradle.properties             # Propiedades de Gradle
```

## 🔧 Configuraciones Importantes

### Application ID
- **Debug**: `com.eduavi.eduavimobile.debug`
- **Release**: `com.eduavi.eduavimobile`

### Versioning
- Actualizar en `pubspec.yaml`: `version: 1.0.0+1`
- `versionName`: 1.0.0
- `versionCode`: 1

### Signing para Release
⚠️ **IMPORTANTE**: Antes de publicar en Google Play Store, debes:

1. Generar una keystore de release:
```bash
keytool -genkey -v -keystore ~/key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias key
```

2. Crear `android/key.properties`:
```properties
storePassword=<password from keystore>
keyPassword=<password from key>
keyAlias=key
storeFile=<location of the keystore file>
```

3. Actualizar `android/app/build.gradle.kts` con la configuración de signing.

## 📋 Checklist para Google Play Store

- ✅ Target SDK 36 configurado
- ✅ Políticas de privacidad implementadas
- ✅ Backup rules configurado
- ✅ Network security config implementado
- ✅ Permisos declarados correctamente
- ✅ App Bundle generado (.aab)
- ⚠️ Keystore de release (pendiente)
- ⚠️ Descripción de la app en Google Play Console
- ⚠️ Screenshots y assets para la store

## 🐛 Troubleshooting

### Error de compilación
```bash
flutter clean
flutter pub get
flutter run
```

### Problemas con el emulador
```bash
flutter devices
flutter emulators
flutter emulators --launch <emulator_id>
```

### Verificar configuración
```bash
flutter doctor
flutter doctor --android-licenses
```

## 📚 Recursos Adicionales

- [Documentación de Flutter](https://flutter.dev/docs)
- [Políticas de Google Play](https://play.google.com/about/developer-policy/)
- [Target API Level](https://developer.android.com/distribute/best-practices/develop/target-sdk)
- [App Bundle Format](https://developer.android.com/guide/app-bundle)

---

**Nota**: Este proyecto está configurado para ser compatible con las últimas políticas de Google Play Store. Asegúrate de probar exhaustivamente antes de publicar en producción.
