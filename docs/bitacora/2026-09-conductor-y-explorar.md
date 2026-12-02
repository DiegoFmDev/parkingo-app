# Home del conductor y pestaña Explorar — septiembre 2026

> Documento histórico. Reconstruido a partir de
> `11_CONDUCTOR_HOME_IMPLEMENTADO.md`, `16_AVANCES_ROL_CONDUCTOR.md`,
> `18_CORRECCIONES_EXPLORAR_TAB.md`, `22_CAMBIOS_EXPLORAR_GRID_2X2.md`,
> `23_RESUMEN_IMPLEMENTACION_GRID.md` y
> `24_MEJORAS_ARMONIA_Y_NAVEGACION.md`.

## Home del conductor

Se implementó el home autenticado con bottom navigation. La pestaña principal
es **Explorar**:

- Header flotante con logo, badge “SCZ” y avatar.
- Mapa de Santa Cruz con anillos y avenidas.
- Cuatro pines con precio y disponibilidad.
- Barra de búsqueda y chips de filtro (por hora, techado, 24/7, QR).
- Botones flotantes de GPS y capas.
- Bottom sheet con la ficha del parqueo y el botón de reserva.

## Correcciones de interacción

| Problema | Solución |
|---|---|
| El mapa era un degradado | Se usó la imagen real del diseño |
| Los pines necesitaban dos toques | `HitTestBehavior.opaque` + 8 px de padding táctil |
| Faltaba header | Header fijo con logo y perfil |
| El bottom nav tapaba contenido | Se oculta al bajar más de 50 px y vuelve al subir (300 ms) |

## Grid 2x2

Cuando **no hay un pin seleccionado**, debajo del mapa se muestran cuatro
tarjetas de acción:

1. **Buscar** — parqueos cercanos.
2. **Mis Reservas** — historial, con badge de cantidad.
3. **Vehículos** — gestión de placas.
4. **Soporte** — ayuda 24/7.

Cuando se toca un pin, las tarjetas desaparecen y aparece el bottom sheet.
Tocar el mismo pin otra vez deselecciona y devuelve el grid.

Se descartaron tarjetas que ya estaban en el mapa (reservar), en el header
(notificaciones) o en un tab (perfil).

## Armonía de color

La primera versión del grid usaba azul y café para diferenciar acciones. Ambos
rompían la paleta. Se unificó:

- Buscar: verde oscuro `#004520`.
- Mis Reservas: verde medio `#006E2D`.
- Vehículos: verde profundo.
- Soporte: dorado `#8B6914` como único acento cálido.
- Banner de descuento: gradiente `#006E2D → #004520`.

## Costo

`explorar_tab.dart` pasó de 1.221 a 1.466 líneas al agregar el grid. Es el
archivo más grande del módulo y el candidato natural a dividirse en widgets
cuando se retome.
