# Configuración de Assets e Iconos - Eduavi Mobile

## 🎨 Colores de Marca

### Colores Principales
- **Amarillo Principal**: `#FFD618` - Color distintivo de Eduavi
- **Amarillo con Transparencia**: `#FFD618` con 33% opacity (`#54FFD618`)
- **Azul Corporativo**: `#004F9F` - Para botones y elementos importantes
- **Verde Teal**: `#009E88` - Color secundario
- **Rojo de Acento**: `#9E0A00` - Para alertas y elementos destacados

### Aplicación de Colores
- **Fondo principal**: Gradiente suave con tonos amarillos y azules claros
- **Botones primarios**: Azul corporativo (`#004F9F`)
- **Logo y elementos destacados**: Amarillo principal (`#FFD618`)
- **Iconos de acción**: Verde teal (`#009E88`)

## 🎯 Iconos de Aplicación

### Archivos Necesarios
Para generar todos los iconos automáticamente, necesitas crear:

1. **Icono principal** (`assets/icons/app_icon.png`):
   - Resolución: 1024x1024 px
   - Formato: PNG con fondo transparente
   - Diseño: Isotipo de Eduavi en amarillo sobre fondo circular

### Generación Automática
Ejecuta el siguiente comando para generar todos los iconos:

```bash
flutter pub run flutter_launcher_icons:main
```

### Iconos Generados
El sistema generará automáticamente:

#### Android
- `android/app/src/main/res/mipmap-*/launcher_icon.png`
- Adaptables a diferentes densidades (mdpi, hdpi, xhdpi, xxhdpi, xxxhdpi)
- Soporte para Android 12+ (Material You)

#### iOS
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
- Múltiples tamaños para diferentes dispositivos
- Soporte para iOS 14+ y versiones anteriores

#### Web
- `web/icons/`
- Favicons y iconos para PWA
- Diferentes tamaños (192x192, 512x512)

## 🖼️ Assets de Imágenes

### Estructura de Carpetas
```
assets/
├── images/
│   ├── logo/
│   │   ├── eduavi_logo_full.png
│   │   ├── eduavi_isotipo.png
│   │   └── eduavi_logo_text.png
│   ├── backgrounds/
│   └── illustrations/
└── icons/
    ├── app_icon.png
    └── eduavi_isotipo.svg
```

## 🎨 Diseño del Login

### Elementos del Diseño
1. **Fondo con gradiente**: Tonos suaves de amarillo a azul claro
2. **Logo circular**: Isotipo de Eduavi con círculos concéntricos
3. **Texto de bienvenida**: "Bienvenido a" + logo de texto
4. **Campos de entrada**: 
   - Usuario (con icono de persona en color teal)
   - Contraseña (con icono de candado en color teal)
5. **Botón principal**: "Ingresar" en azul corporativo
6. **Elementos adicionales**:
   - ¿Olvidaste tu contraseña?
   - Opción de login con Google
   - Enlace de registro

### Especificaciones Técnicas
- **Espaciado**: Márgenes de 24px
- **Bordes redondeados**: 12px para campos y botones
- **Sombras**: Sombras suaves para profundidad
- **Tipografía**: Roboto con pesos personalizados

## 📱 Configuración de Play Store

### Assets Requeridos
1. **Icono de aplicación**: 512x512px (PNG)
2. **Banner de función**: 1024x500px
3. **Screenshots**:
   - Teléfono: 16:9 o 9:16 ratio
   - Tablet: 16:10 o 10:16 ratio
   - Mínimo 2, máximo 8 por tipo de dispositivo

### Información de la App
- **Nombre**: Eduavi Mobile
- **Descripción corta**: "Orientar, facilitar y conectar"
- **Categoría**: Educación
- **Clasificación de contenido**: Para todas las edades

## 🛠️ Comandos Útiles

### Generar Iconos
```bash
# Generar todos los iconos
flutter pub run flutter_launcher_icons:main

# Solo Android
flutter pub run flutter_launcher_icons:main -p android

# Solo iOS
flutter pub run flutter_launcher_icons:main -p ios
```

### Verificar Assets
```bash
# Listar todos los assets
flutter pub deps --style=tree

# Verificar que los assets estén disponibles
flutter analyze
```

### Optimizar Imágenes
```bash
# Instalar herramientas de optimización
sudo apt install optipng jpegoptim

# Optimizar PNGs
find assets/ -name "*.png" -exec optipng -o7 {} \;

# Optimizar JPEGs
find assets/ -name "*.jpg" -exec jpegoptim --max=85 {} \;
```

## 📝 Notas de Implementación

1. **Consistencia visual**: Todos los elementos siguen el sistema de diseño de Eduavi
2. **Responsividad**: El diseño se adapta a diferentes tamaños de pantalla
3. **Accesibilidad**: Contraste adecuado y soporte para lectores de pantalla
4. **Performance**: Imágenes optimizadas y lazy loading cuando sea necesario

## 🎯 Próximos Pasos

1. [ ] Crear el icono principal en 1024x1024
2. [ ] Ejecutar generación de iconos
3. [ ] Probar en diferentes dispositivos
4. [ ] Crear screenshots para Play Store
5. [ ] Configurar metadatos de la aplicación