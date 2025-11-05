#!/bin/bash

# Script para compilar la aplicación para producción
echo "🚀 Iniciando compilación para producción..."

# Limpiar compilaciones anteriores
echo "🧹 Limpiando compilaciones anteriores..."
flutter clean

# Obtener dependencias
echo "📦 Obteniendo dependencias..."
flutter pub get

# Generar código si es necesario
echo "🔧 Generando código..."
flutter packages pub run build_runner build --delete-conflicting-outputs || echo "No build_runner encontrado, continuando..."

# Compilar APK para release
echo "🏗️ Compilando APK de release..."
flutter build apk --release --target-platform android-arm,android-arm64,android-x64

# Compilar App Bundle para Google Play Store
echo "📱 Compilando App Bundle para Google Play Store..."
flutter build appbundle --release

echo "✅ Compilación completada!"
echo ""
echo "📁 Archivos generados:"
echo "   APK: build/app/outputs/flutter-apk/app-release.apk"
echo "   App Bundle: build/app/outputs/bundle/release/app-release.aab"
echo ""
echo "🎯 El App Bundle (.aab) es el formato recomendado para Google Play Store"