# Arranque del proyecto — septiembre 2026

> Documento histórico. Reconstruido a partir de `PROGRESS.md`,
> `RESUMEN_EJECUTIVO.md`, `SETUP_COMPLETE.md`, `6_RESUMEN_PROGRESO_ACTUAL.md`,
> `9_ESTRUCTURA_COMPLETA_FEATURES.md`, `10_RESUMEN_ESTRUCTURA_CREADA.md` y
> `ESTRUCTURA_PARKINGO.md`.

## Qué se hizo

Se creó el proyecto Flutter y se definió la arquitectura antes de escribir
pantallas:

- **Clean Architecture + Feature-First + MVVM**.
- `lib/core/` para tema, constantes, red, storage y widgets compartidos.
- `lib/features/` con un directorio por dominio, cada uno con `domain`,
  `data` y `presentation`.
- Dependencias base: `provider`, `go_router`, `google_fonts`, `flutter_svg`,
  `qr_flutter`, `shared_preferences`, `intl`, `equatable`, `lottie`.

Se crearon **20 features** y **21 páginas** con estructura completa y
comentarios `TODO`. Solo tres tenían UI real:

1. Splash.
2. Home invitado.
3. Login / registro.

El resto quedó como andamiaje para implementar después.

## Sistema de diseño

- 40+ colores extraídos del diseño original.
- 11 estilos de texto con Inter (vía `google_fonts`).
- Tema Material 3.
- Constantes de espaciado, radios y validaciones.
- Widgets base: `ParkingoButton` (4 variantes) y `LoadingIndicator`.

## Decisión de fondo

Se eligió **datos de ejemplo locales** para validar la experiencia antes de
conectar el backend. El objetivo era probar navegación, jerarquía visual y
flujos completos sin depender de una API.

## Un detalle que quedó para siempre

`PROGRESS.md` menciona una carpeta `authentication/` “preexistente” que se
mantuvo aunque el módulo real se llamó `auth/`. Quedó vacía y nadie la importa.
Es la deuda estructural más vieja del proyecto: dos nombres para lo mismo.

## Contexto histórico

Los resúmenes de esa etapa hablan de 8 %, 13 % y 15 % de avance, y de “3 de 25
tareas”. Esos números corresponden al andamiaje inicial y ya no describen el
estado del código. Se conservan solo como referencia de cronología.
