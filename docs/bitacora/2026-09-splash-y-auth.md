# Splash y autenticación — septiembre 2026

> Documento histórico. Reconstruido a partir de `1_SPLASH_IMPLEMENTADO.md`,
> `2_SPLASH_FIXES.md`, `3_SPLASH_ANIMACIONES_FINALES.md`,
> `4_SPLASH_COMPLETO.md`, `5_GUEST_HOME_Y_SPLASH_HTML_ORIGINAL.md`,
> `7_SPLASH_RESTAURADO_Y_NAVEGACION_CORREGIDA.md`,
> `8_AUTH_LOGIN_REGISTRO_IMPLEMENTADO.md` y
> `19_CORRECCIONES_SPLASH_Y_HEADER.md`.

## Splash: tres versiones hasta encontrar la buena

1. **Anillos tipo borde.** Cuatro anillos concéntricos (200, 260, 320 y 380 px)
   con escala sutil (0.98–1.03) y opacidad decreciente hacia afuera.
2. **SVG con la ciudad.** Cinco anillos dibujados con `CustomPainter`, avenidas
   radiales y rotación de 160 segundos, imitando el HTML original. Los mensajes
   cambiaban cada 2,4 s.
3. **Vuelta a los bordes.** Se descartó el SVG por complejidad y peso visual.
   Quedó la versión 1, que es la que está en el código.

### Decisión final

- Cuatro anillos tipo borde, loop de 3 segundos.
- Texto **fijo**: “Iniciando en Santa Cruz…” y “Verificando garitas y sensores
  IoT”. Solo se animan la barra y el porcentaje.
- Duración total: **3,5 segundos**.
- Navegación automática con `pushReplacement` al home invitado.

La justificación fue simple: el splash tiene que mostrar marca y dar sensación
de carga, no contar una historia. Los mensajes rotativos distraían.

### Problema técnico resuelto

`Spacer()` dentro de un `Column` dentro de un `SingleChildScrollView` lanzaba
`RenderFlex`. Se resolvió envolviendo el contenido en `IntrinsicHeight`, que
da la altura intrínseca que el `Spacer` necesita.

### Un error que no se repitió

En un momento existieron **dos** `GuestHomePage`: un placeholder dentro de
`splash_page.dart` y el real en `features/guest/`. Se borró el placeholder y la
navegación apunta al real.

## Autenticación

Se reescribió `auth_page.dart` siguiendo el HTML oficial:

- **Segmented control** estilo iOS con indicador deslizante (300 ms).
- **“Registrarse” por defecto**, para priorizar usuarios nuevos.
- Botones sociales (Google, Apple) **arriba**; formulario de correo **abajo**.
- El texto de ayuda y el placeholder de contraseña cambian según el modo.
- Header “Acceso Seguro” con candado y footer de seguridad.
- Al registrarse, el flujo sigue a la verificación OTP.

## Resultado

El splash y el acceso quedaron cerrados visualmente. El siguiente bloque de
trabajo fue el home del conductor.
