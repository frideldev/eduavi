# Script para crear imagen placeholder del isotipo
# Este script creará una representación base64 de una imagen PNG simple

# Crear imagen simple con el isotipo usando el archivo SVG actualizado
convert -size 512x512 xc:"#FFD618" \
    -fill white \
    -stroke white \
    -strokewidth 8 \
    -draw "circle 256,256 356,256" \
    -draw "circle 256,256 320,256" \
    -draw "circle 256,256 290,256" \
    -draw "circle 256,256 260,256" \
    -fill white \
    -draw "circle 256,256 246,256" \
    -draw "circle 320,200 326,200" \
    assets/images/eduavi_isotipo.png

echo "Isotipo placeholder creado"