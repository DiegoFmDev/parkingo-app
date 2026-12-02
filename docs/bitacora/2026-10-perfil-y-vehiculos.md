# Perfil, vehículos y calificación — octubre 2026

> Documento histórico. Reconstruido a partir de
> `25_REDISENO_TAB_PERFIL.md` y
> `27_PANTALLA_REGISTRAR_VEHICULO_Y_MEJORAS_PERFIL.md`.

## Perfil con tarjeta principal

El tab de perfil se rehízo como una **hero card**:

- Avatar circular con badge de verificación.
- Nombre, teléfono y badge “VIP cruceño”.
- Botón de edición.
- Dos bloques de estadísticas:
  - **Billetera ParkinGo**: saldo (Bs 45,00) y botón “Recargar QR”.
  - **Pases usados**: 24 reservas y acceso rápido a los anillos 1–4.

Debajo, cuatro accesos con icono, título y subtítulo:

1. Vehículos — `#004520`.
2. Pagos — `#006E2D`.
3. Historial — `#0048C1`.
4. Notificaciones — `#8B6914`.

Al final, “Cerrar sesión” en tono de error (`#FFDAD6` / `#93000A`) y el pie
“Hecho con orgullo cruceño”.

## Registrar vehículo

Pantalla modal en dos pasos, inspirada en el diseño de “Garita Pass”:

- **Placa boliviana** con bandera, “BOL”, “SANTA CRUZ”, input en mayúsculas,
  check de verificación y badge “LPR Compatible”.
- **Tipo de vehículo** en grid 2x2: estándar, altura estándar, plaza amplia y
  espacio dedicado. Seleccionado en verde `#0D5F30`.
- **Marca y modelo** con chips sugeridos (Toyota RAV4, Suzuki Swift, Toyota
  Hilux, Nissan Kicks).
- **Color** con cinco muestras circulares.
- CTA fijo al pie: “Guardar y Continuar Reserva”.
- Microcopy de seguridad y nota de validación por operador y lector LPR.

## Por qué la placa tiene tanto peso

Es el dato que usan el operador y el lector de patentes para validar el ingreso.
Por eso el formulario la trata como campo crítico: mayúsculas, verificación
visual y aviso de que se compara con la lectura automática.

## Estado en el código

- `conductor/presentation/widgets/perfil_tab.dart`.
- `conductor/presentation/pages/registrar_vehiculo_page.dart`.
- `conductor/presentation/pages/mis_vehiculos_page.dart`.

Los módulos `features/profile/` y `features/vehicles/` siguen con una página
base de 1 KB; el código real vive dentro de `conductor/`.
