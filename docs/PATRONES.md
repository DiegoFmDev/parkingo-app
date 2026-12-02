# Patrones y convenciones

El objetivo de este documento es que el proyecto siga creciendo **sin mezclar
responsabilidades** y sin que dos personas resuelvan lo mismo de dos maneras.
Si algo de acá no se cumple en el código actual, el código es la deuda: se
corrige, no se copia.

## 1. Un dominio, una carpeta

- Cada módulo de `lib/features/` representa un **dominio de negocio**, no una
  pantalla: `auth`, `conductor`, `propietario`, `operador`, `parking`, `shift`.
- Una pantalla nueva **no** crea un módulo nuevo. Se agrega como página dentro
  del módulo al que pertenece.
- Si la pantalla la usan dos roles, va a `core/widgets` (si es UI pura) o se
  comparte por contrato en `core`.
- **Nunca** dos módulos con el mismo significado. El caso histórico es
  `auth` vs `authentication`: se queda `auth` y el otro se elimina.

## 2. Nombres

| Elemento | Convención | Ejemplo |
|---|---|---|
| Archivo | `snake_case.dart` | `detalle_parqueo_page.dart` |
| Clase | `PascalCase` | `DetalleParqueoPage` |
| Página completa | sufijo `Page` | `pago_qr_page.dart` |
| Pestaña | sufijo `Tab` | `explorar_tab.dart` |
| Widget reutilizable | sufijo `Widget` o nombre descriptivo | `parkingo_button.dart` |
| ViewModel / estado | sufijo `ViewModel` u operación | `AuthOperation` |
| Repositorio | contrato + `Impl` | `RegistrationRepository` / `HttpRegistrationRepository` |
| Constante | `camelCase` en clase | `AppConstants.spaceLg` |

Los dominios de negocio se nombran en español (`conductor`, `propietario`,
`operador`); la infraestructura y lo genérico, en inglés (`auth`, `profile`,
`vehicles`, `core`). No se traduce lo que ya existe.

## 3. Forma de un módulo

```
features/<dominio>/
├── domain/
│   ├── entities/          modelos de negocio puros
│   └── repositories/      contratos abstractos
├── data/
│   ├── datasources/       API, storage o mock
│   ├── models/            DTO con fromJson/toJson
│   └── repositories/      implementaciones de los contratos
└── presentation/
    ├── pages/             una pantalla = un archivo
    ├── widgets/           piezas de esa pantalla
    └── viewmodels/        estado y acciones
```

Reglas de dependencia:

- `domain` **no** importa Flutter, Dio ni nada de `data`.
- `data` puede importar `domain`; nunca `presentation`.
- `presentation` importa `domain` (contratos y entidades). No llama a `data`
  directamente.

## 4. Estado

- Se usa **Provider + `ChangeNotifier`**.
- El viewmodel expone estado inmutable y métodos con intención
  (`register()`, `verifyOtp()`, `loadParkings()`), no setters sueltos.
- La página escucha y renderiza; no contiene reglas de negocio.
- Los errores se modelan como estado (`AuthFailure`), no como `print`.

## 5. UI

- **Color**: siempre desde `AppColors`. No hex sueltos en widgets.
- **Espaciado y radios**: desde `AppConstants` (`spaceXs`…`spaceXl`,
  `radiusMd`…). No números mágicos.
- **Texto**: desde `Theme.of(context).textTheme`. No `TextStyle` ad hoc.
- **Botones**: `ParkingoButton` para acciones principales.
- **Responsive**: `SafeArea`, `SingleChildScrollView` cuando hay formularios,
  `ConstrainedBox` con ancho máximo en tablet. Probar a **320 px** de ancho.
- **Animaciones**: `AnimationController` con `vsync`; Lottie solo para piezas
  exportadas por diseño.
- Un widget de más de ~300 líneas se parte en widgets privados del mismo
  archivo o en `presentation/widgets/`.

## 6. Red y datos

- La URL base **no** se escribe en el código de features: se lee de
  `ApiConfig` y se define con `--dart-define=API_BASE_URL=...`.
- Las llamadas pasan por `DioClient` (timeouts e interceptor centralizados).
- Los secretos **no** van al repositorio: ni `.env`, ni keystores, ni tokens.
  En el equipo se guardan en el cofre de credenciales.
- Todo dato de demostración debe ser explícito: archivo `mock_*` o repositorio
  mock. Nunca datos falsos escondidos en una página.
- Los DTO llevan `fromJson`/`toJson`; las entidades de `domain` no saben de JSON.

## 7. Assets

- Carpetas declaradas en `pubspec.yaml`: `assets/images/`,
  `assets/images/splash/`, `assets/animations/`.
- Una carpeta nueva de assets **se declara** antes de usarla, o el archivo no
  se empaqueta.
- `assets/parkingo-source/` es el kit de diseño (SVG por capas, PNG 1x–4x,
  `animation-spec.json`). No se declara y no se usa en runtime: es fuente para
  regenerar iconos, no un asset de la app.
- Nombres en `kebab-case`, sin espacios ni acentos.

## 8. TODO

Todo pendiente en código se marca con área:

```dart
// TODO: [Navigation] Migrar a go_router con guards por rol
// TODO: [API] Reemplazar el repositorio mock por el endpoint real
// TODO: [Camera] Escanear QR con la cámara
```

El área entre corchetes permite buscar por tema (`grep "TODO: \[API\]"`) y
saber qué falta sin leer todo el archivo.

## 9. Git

- Mensajes con prefijo: `Feat:`, `Fix:`, `Refactor:`, `docs:`, `test:`.
- Un commit, un tema. No mezclar renombre de archivos con cambio de lógica.
- Nunca se commitea: `build/`, `.dart_tool/`, `.idea/`, `.qodo/`, `*.iml`,
  `local.properties`, `key.properties`, `*.jks`, `.env`.
- Antes de commitear: `flutter analyze` y `flutter test`.

## 10. Checklist antes de abrir un PR

- [ ] ¿La pantalla vive en el módulo correcto y no creó uno nuevo?
- [ ] ¿Los colores, espacios y textos salen de `AppColors`, `AppConstants` y
      el tema?
- [ ] ¿La lógica está en el viewmodel y no en el widget?
- [ ] ¿Los datos falsos están en un `mock_*` identificable?
- [ ] ¿Se probó a 320 px y con el teclado abierto?
- [ ] ¿`flutter analyze` sin errores nuevos?
- [ ] ¿El commit tiene un solo tema y un mensaje con prefijo?
