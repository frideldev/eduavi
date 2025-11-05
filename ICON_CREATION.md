# Instrucciones para Crear el Icono de la Aplicación

## 📋 Especificaciones del Icono

### Diseño Base
- **Forma**: Círculo o cuadrado redondeado
- **Tamaño**: 1024x1024 px
- **Formato**: PNG con transparencia
- **Color de fondo**: Amarillo Eduavi (#FFD618)

### Elementos del Diseño
1. **Fondo circular amarillo** (#FFD618)
2. **Isotipo central**: Forma de cabeza estilizada con círculos concéntricos
3. **Círculos concéntricos**: 3-4 círculos en blanco
4. **Punto central**: Círculo pequeño blanco
5. **Elemento decorativo**: Pequeño punto en la esquina superior derecha

## 🎨 Creación del Icono

### Opción 1: Usando el Widget de Flutter
Puedes usar el código del widget `EduaviLogo` para generar el icono:

```dart
// Ejecutar este código en una app Flutter para capturar el widget
EduaviLogo(
  size: 1024,
  backgroundColor: EduaviColors.primary,
)
```

### Opción 2: Diseño Manual
1. Crear un canvas de 1024x1024 px
2. Fondo amarillo (#FFD618) en forma circular
3. Agregar los círculos concéntricos en blanco
4. Agregar el punto central
5. Agregar elemento decorativo

### Opción 3: Usar el SVG Existente
Convertir el archivo `assets/icons/eduavi_isotipo.svg` a PNG:

```bash
# Usando Inkscape (Linux)
inkscape --export-png=assets/icons/app_icon.png --export-width=1024 --export-height=1024 assets/icons/eduavi_isotipo.svg

# Usando ImageMagick
convert -background transparent -resize 1024x1024 assets/icons/eduavi_isotipo.svg assets/icons/app_icon.png
```

## 🔧 Generación de Iconos

Una vez que tengas el archivo `assets/icons/app_icon.png`:

```bash
# Generar todos los iconos para todas las plataformas
flutter pub run flutter_launcher_icons:main
```

## 📱 Verificación

Después de generar los iconos:

1. **Android**: Verifica en `android/app/src/main/res/mipmap-*/`
2. **iOS**: Verifica en `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
3. **Web**: Verifica en `web/icons/`

## 🎯 Resultado Esperado

El icono final debe:
- ✅ Ser recognizable como Eduavi
- ✅ Tener buena visibilidad en diferentes fondos
- ✅ Mantener la identidad visual de la marca
- ✅ Cumplir con las guías de cada plataforma

## 📝 Notas

- **Android 12+**: Soporta iconos adaptativos
- **iOS**: Requiere múltiples tamaños
- **Web**: Se usa como favicon y para PWA
- **Transparencia**: Solo para ciertos formatos, usa fondo sólido si es necesario