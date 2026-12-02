# Marca, logo y nombre — octubre 2026

> Documento histórico. Reconstruido a partir de
> `13_CONFIGURACION_LOGO.md` y `20_CONFIGURACION_NOMBRE_APP.md`.

## El logo

La marca combina tres piezas: la **cruz** de Santa Cruz, un **auto** y la
palabra **ParkinGo**. Se reconstruyó como vectores con curvas Bézier a partir
de un PNG de 384 × 384, con fondo transparente.

El kit de diseño quedó en `assets/parkingo-source/`:

- `index.html` — referencia visual y animación de 3,6 s.
- `parkingo-logo.svg` y capas separadas (`cross.svg`, `car.svg`,
  `wordmark.svg`) con el mismo `viewBox` para animarlas por separado.
- Versiones recortadas `*-tight.svg`.
- PNG 1x, 2x, 3x y 4x, más un máster de 2400 px.
- `animation-spec.json` con colores, duraciones, desplazamientos y curvas.
- `LEEME.md` con instrucciones de migración a Flutter.

La animación del splash es una demo de 3,6 segundos; en producción debe
sincronizarse con la inicialización real de la app.

## Nombre

| Contexto | Formato | Valor |
|---|---|---|
| Nombre visible | PascalCase | `ParkinGo` |
| Paquete Dart | snake_case | `parkingo_app` |
| Package Android | dot notation | `com.example.parkingo_app` |
| Bundle iOS | dot notation | `com.example.parkingo_app` |
| Proyecto Firebase | kebab/snake | `parkingo-app` |

`parkingo_app` se mantiene para identificadores, variables y rutas. `ParkinGo`
es solo el nombre que ve el usuario.

## Iconos

Se generaron iconos de launcher para Android (mipmap y adaptativo, en todas las
densidades) e iOS (`AppIcon.appiconset`) con `flutter_launcher_icons`.

## Un traspié con el archivo del logo

En la limpieza de logos se movió `assets/images/logo.png` a
`assets/parkingo-source/logo.png`, pero `core/widgets/parkingo_logo.dart`
seguía apuntando a la ruta vieja. El widget tiene `errorBuilder`, así que no
rompía la app: mostraba el icono de respaldo.

Se restauró una copia en `assets/images/logo.png`. El archivo original sigue en
el kit. Lección: cuando se mueve un asset, hay que buscar la ruta en todo
`lib/` antes de dar el cambio por terminado.
