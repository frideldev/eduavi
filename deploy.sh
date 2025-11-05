#!/bin/bash

# Script para deploy de EduAvi Web Admin
# Uso: ./deploy.sh [netlify|vercel|ftp]

BUILD_DIR="/mnt/DATOS/Proyectos/eduavi/eduavimobile/build/web"

case $1 in
  "netlify")
    echo "📦 Desplegando en Netlify..."
    if command -v netlify &> /dev/null; then
      cd $BUILD_DIR
      netlify deploy --prod --dir .
    else
      echo "❌ Netlify CLI no está instalado. Instálalo con: npm install -g netlify-cli"
      echo "💡 O sube manualmente la carpeta build/web a netlify.com"
    fi
    ;;
    
  "vercel")
    echo "📦 Desplegando en Vercel..."
    if command -v vercel &> /dev/null; then
      cd $BUILD_DIR
      vercel --prod
    else
      echo "❌ Vercel CLI no está instalado. Instálalo con: npm install -g vercel"
      echo "💡 O sube manualmente la carpeta build/web a vercel.com"
    fi
    ;;
    
  "firebase")
    echo "📦 Desplegando en Firebase Hosting..."
    if command -v firebase &> /dev/null; then
      # Copiar build a public si no existe
      if [ ! -d "public" ]; then
        cp -r $BUILD_DIR ./public
      fi
      firebase deploy --only hosting
    else
      echo "❌ Firebase CLI no está instalado. Instálalo con: npm install -g firebase-tools"
    fi
    ;;
    
  "ftp")
    echo "📦 Preparando archivos para FTP..."
    echo "✅ Archivos listos en: $BUILD_DIR"
    echo "📁 Sube todo el contenido de esa carpeta a tu hosting vía FTP"
    echo "📋 Archivos importantes:"
    ls -la $BUILD_DIR
    ;;
    
  *)
    echo "🚀 EduAvi Web Admin - Script de Deploy"
    echo ""
    echo "Uso: $0 [opción]"
    echo ""
    echo "Opciones disponibles:"
    echo "  netlify   - Deploy automático a Netlify"
    echo "  vercel    - Deploy automático a Vercel" 
    echo "  firebase  - Deploy automático a Firebase Hosting"
    echo "  ftp       - Mostrar archivos para FTP manual"
    echo ""
    echo "📁 Archivos build listos en: $BUILD_DIR"
    echo "📊 Tamaño total:"
    du -sh $BUILD_DIR
    ;;
esac