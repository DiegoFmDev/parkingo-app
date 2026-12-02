# ParkinGo — HTML y assets para Flutter

Abre index.html en un navegador; funciona sin conexión. El HTML contiene el SVG y no necesita las carpetas de assets para mostrarse.

## Logo mejorado
Se ha retrazado la imagen original de 384 × 384 px con curvas Bézier. SVG sin imágenes incrustadas, sin fuentes externas y con fondo transparente. La palabra ParkinGo también son curvas. Es una reconstrucción suavizada: el PNG de origen limita el detalle recuperable.

## Archivos
- assets/parkingo-logo.svg: logo completo vectorial.
- assets/cross.svg, car.svg y wordmark.svg: capas con el MISMO viewBox, para superponerlas y animarlas por separado.
- assets/*-tight.svg: versiones recortadas de cada elemento para otros usos; no utilizarlas en el mismo Stack sin ajustar su posición.
- assets/*.png: versiones transparentes de 288 × 215 px.
- assets/2.0x, 3.0x y 4.0x: variantes a 576 × 430, 864 × 645 y 1152 × 860 px.
- assets/parkingo-logo-2400.png: logo de 2400 px de ancho, generado desde el vector.
- animation-spec.json: colores, duraciones, desplazamientos y curvas.

## Migración a Flutter
Copia assets/ a tu proyecto y declara la carpeta en pubspec.yaml:

```yaml
flutter:
  assets:
    - assets/
```

La alternativa PNG funciona con Image.asset('assets/parkingo-logo.png'); conserva las carpetas 2.0x, 3.0x y 4.0x para la selección por densidad. Para los SVG utiliza un renderizador SVG compatible.

Para recrear la animación, coloca cross, car y wordmark en un Stack del mismo tamaño, con relación de aspecto 288/215 y ajuste contain. Los desplazamientos del manifiesto están en unidades del SVG: multiplícalos por anchoDelLogo/288. El pivote de la cruz es (145, 42) dentro del viewBox. Utiliza opacidad, traslación y escala según animation-spec.json.

El mapa tenue, los círculos, el fondo y la barra son formas de CSS, no partes del logo. Puedes recrearlos con gradientes y dibujo de líneas en Flutter. El HTML es la referencia visual completa.

La barra representa una demostración de 3.6 segundos, no una carga real. En producción sincronízala con la inicialización de tu aplicación. El evento parkingo:splash-ready se emite al terminar la demo. La animación corresponde a una pantalla Flutter después del arranque; el splash nativo inicial debe usar un logo estático.

## Fondos exportados
assets/background-portrait.svg y background-landscape.svg contienen aproximaciones estáticas del fondo CSS, junto con PNG a doble resolución (780 × 1688 y 2880 × 1800). Puedes usar los PNG con ajuste cover; para una equivalencia adaptable exacta, recrea el fondo como formas. Los SVG de fondo usan máscaras y patrones, por lo que su soporte depende del renderizador. Los SVG del logo solo utilizan trazados y transformaciones.
