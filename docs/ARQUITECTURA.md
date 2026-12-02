# Arquitectura

## Resumen

| Dato | Valor |
|---|---|
| Framework | Flutter 3.41.7 · Dart 3.11.5 |
| Patrón | Clean Architecture + Feature-First + MVVM |
| Estado | Provider (`ChangeNotifier`) |
| Navegación | `Navigator` (imperativa) |
| Red | Dio + interceptor |
| Almacenamiento | `shared_preferences` · `flutter_secure_storage` |
| Diseño | Material 3, tipografía Inter, paleta propia |

## Capas

```
presentation   páginas · widgets · viewmodels
      ↓
   domain      entidades · contratos de repositorio
      ↓
    data       datasources · modelos · implementaciones
```

La regla es de dependencia hacia adentro: `presentation` conoce a `domain`,
`data` implementa los contratos de `domain`, y `domain` no importa Flutter ni Dio.

## Mapa de `lib/`

```
lib/
├── main.dart                 arranque: material app + SplashPage
├── core/
│   ├── config/api_config.dart        endpoints y base URL
│   ├── constants/app_constants.dart  nombre, versión, espaciados, validaciones
│   ├── constants/mock_credentials.dart  usuarios de demostración
│   ├── network/dio_client.dart       Dio singleton
│   ├── network/api_interceptor.dart  cabeceras / token
│   ├── storage/secure_storage.dart   token y datos sensibles
│   ├── theme/                        colores, tipografía, tema
│   └── widgets/                      botón, loader, logo
└── features/                 un directorio por dominio
```

## Módulos

El código real de los flujos de conductor está concentrado en
`features/conductor/`; los demás directorios son módulos por dominio con
páginas base.

| Módulo | Archivos | Estado | Piezas principales |
|---|---:|---|---|
| `splash` | 2 | Implementado | `splash_page.dart` (animación + progreso) |
| `guest` | 1 | Implementado | `guest_home_page.dart` (explorador público) |
| `auth` | 11 | Implementado | `auth_page`, `registration_details_page`, `http_registration_repository` |
| `otp` | 1 | Implementado | `otp_verification_page.dart` |
| `conductor` | 13 | Implementado | `explorar_tab`, `detalle_parqueo_page`, `pago_qr_page`, `mis_reservas_tab`, `perfil_tab`, `registrar_vehiculo_page` |
| `parking` | 2 | Página base | `parking_detail_page`, `booking_payment_page` |
| `active_pass` | 1 | Página base | `active_pass_page` |
| `vehicles` | 1 | Página base | `vehicles_page` |
| `profile` | 1 | Página base | `profile_page` |
| `propietario` | 1 | Página base | `propietario_dashboard_page` |
| `operador` | 2 | Página base | `operador_panel_page`, `presential_entry_page` |
| `shift` | 1 | Página base | `shift_close_page` |
| `admin` | 1 | Página base | `admin_dashboard_page` |
| `notifications` | 1 | Página base | `notifications_page` |
| `welcome` | 1 | Página base | `welcome_page` |
| `role_selector` | 1 | Página base | `role_selector_page` |
| `forgot_password` | 1 | Página base | `forgot_password_page` |
| `authentication` | 0 | Vacío | resto de una estructura anterior |

> **Ojo con `authentication/`**: está vacío y nadie lo importa. El módulo real es
> `auth/`. Tener los dos con nombres parecidos es la principal fuente de
> confusión al buscar código. Ver "Deuda conocida".

## Flujo de navegación

```
main.dart
   └─ SplashPage (3.5 s)
        └─ GuestHomePage            exploración sin cuenta
             └─ AuthPage            login / registro
                  ├─ OtpVerificationPage
                  └─ ConductorHomePage
                       ├─ ExplorarTab
                       ├─ BuscarTab
                       ├─ PasesTab
                       ├─ SoporteTab
                       └─ PerfilTab
```

`main.dart` usa `home:` y `Navigator.pushReplacement`. La dependencia
`go_router` está en `pubspec.yaml` pero **todavía no se usa**: no hay
`GoRouter` ni rutas declarativas en el código. Si se adopta, hay que migrar el
flujo completo de una vez, no a medias.

## Datos y red

- `ApiConfig.baseUrl` se define con `--dart-define=API_BASE_URL`; por defecto
  apunta a `http://192.168.0.145:3000/api` (servidor de desarrollo en red local).
- Endpoints declarados: `/auth/login`, `/auth/register`, `/auth/verify-otp`,
  `/auth/resend-otp`, `/auth/me`.
- `DioClient` es un singleton con timeouts de 15 s e interceptor.
- `HttpRegistrationRepository` usa la API real para el registro.
- El resto de los flujos usa datos de ejemplo locales
  (`mock_credentials.dart` y los repositorios mock de cada feature).

> La IP por defecto es de una red privada. No debe quedar en un repositorio
> público; para producción se pasa `API_BASE_URL` en el build.

## Diseño

| Archivo | Contenido |
|---|---|
| `core/theme/app_colors.dart` | Paleta completa y sombras |
| `core/theme/app_typography.dart` | 11 estilos con Inter |
| `core/theme/app_theme.dart` | `ThemeData` Material 3 |
| `core/constants/app_constants.dart` | Espaciados, radios, validaciones, versión |

Paleta base:

| Rol | Hex |
|---|---|
| Primary | `#004520` |
| Secondary | `#006E2D` |
| Tertiary | `#00348F` |
| Error | `#BA1A1A` |
| Acento azul | `#0048C1` |
| Acento dorado | `#8B6914` |
| Verde de acción | `#0D5F30` |

## Assets

`pubspec.yaml` declara tres carpetas:

```yaml
assets:
  - assets/images/
  - assets/images/splash/
  - assets/animations/
```

Además existe `assets/parkingo-source/`, que **no** se declara y **no** se
empaqueta: es el kit de diseño del logo (SVG por capas, PNG 1x–4x,
`animation-spec.json`, `LEEME.md` e `index.html` de referencia). Se conserva
completo porque las variantes sirven para regenerar iconos y animaciones.

> `core/widgets/parkingo_logo.dart` espera `assets/images/logo.png`. Ese archivo
> se había movido al kit; se restauró una copia en `assets/images/` para que el
> widget resuelva sin tocar el código.

## Pruebas

`test/auth/registration_test.dart` cubre:

- contrato mínimo: contraseña de 6 caracteres y OTP numérico;
- envío duplicado bloqueado y errores de red conservados;
- multipart con el documento y el rol exacto;
- paso 2 del registro: validaciones, términos y datos;
- OTP incorrecto y reenvío con espera de 60 s;
- layout a 320 px con texto grande y teclado, sin overflow.

```bash
flutter test
flutter analyze
```

## Deuda conocida

| Tema | Detalle | Riesgo |
|---|---|---|
| `authentication/` vacío | Convive con `auth/` | Confusión al buscar código |
| `support` anidado en `splash/` | `splash/presentation/pages/support/...` no se usa | Ruta absurda, código muerto |
| Páginas base | 15 módulos con una página de ~1 KB y TODO | Parecen implementados y no lo están |
| `go_router` sin usar | Dependencia declarada, navegación imperativa | Dos modelos mentales de navegación |
| `conductor/` concentra todo | Perfil, vehículos y pases viven ahí | Los módulos `profile`/`vehicles`/`active_pass` quedan vacíos |
| Dos tabs de pases | `pases_tab.dart` y `mis_reservas_tab.dart` | Duplicación de UI |
| Logo | `parkingo_logo.dart` no se usa en ninguna pantalla | Widget huérfano |
| Imágenes remotas | `guest_home_page` y `explorar_tab` cargan fotos de `lh3.googleusercontent.com` | Dependencia externa que puede caerse |
| Tests | Solo cubren registro/auth | Sin cobertura de conductor ni pagos |
