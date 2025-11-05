# Comandos útiles para el desarrollo

## Verificar la configuración del proyecto
flutter doctor -v

## Listar dispositivos disponibles
flutter devices

## Ejecutar en diferentes modos
flutter run -d emulator-5554                    # Debug mode
flutter run --release -d emulator-5554          # Release mode  
flutter run --profile -d emulator-5554          # Profile mode

## Limpiar y reconstruir
flutter clean && flutter pub get && flutter run

## Compilar para producción
flutter build apk --release --target-platform android-arm,android-arm64,android-x64
flutter build appbundle --release

## Analizar el tamaño de la APK
flutter build apk --analyze-size --target-platform android-arm64

## Generar iconos de la aplicación (si tienes flutter_launcher_icons)
flutter pub run flutter_launcher_icons:main

## Verificar la configuración de Gradle
cd android && ./gradlew tasks

## Limpiar cache de Gradle
cd android && ./gradlew clean

## Ver logs detallados del dispositivo
flutter logs -d emulator-5554