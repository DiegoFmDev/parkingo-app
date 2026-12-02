<h1 align="center">ParkinGo</h1>

<p align="center">
  <strong>Estacioná sin vueltas.</strong><br>
  Red inteligente de parqueos para Santa Cruz de la Sierra, Bolivia.
</p>

<p align="center">
  <img src="docs/img/explorar.png" width="300" alt="Pantalla Explorar de ParkinGo">
</p>

ParkinGo conecta a quien busca estacionamiento con quien tiene una plaza libre.
En una sola app se encuentra el parqueo, se compara precio y distancia, se reserva,
se paga con QR y se guarda el pase digital en el teléfono.

Está pensada para la ciudad: anillos, barrios, placas y moneda boliviana.
La versión actual es la **2.4.0**.

---

## Tres formas de usarla

<p align="center">
  <img src="docs/img/roles.png" width="260" alt="Selección de rol en ParkinGo">
</p>

### 🚗 Conductor

Busca una plaza y la reserva en segundos.

- Mapa con parqueos cercanos, precio por hora y disponibilidad en vivo.
- Filtros por techado, 24 horas, carga eléctrica y cercanía.
- Ficha de cada parqueo con foto, calificación, croquis y horarios.
- Reserva, pago con QR Simple y comprobante digital.
- Pase activo con código QR y contador de tiempo restante.
- Vehículos, historial de reservas, calificación de la estadía y soporte 24/7.

### 🏠 Propietario y anfitrión

Administra las plazas como un negocio.

- Panel con ocupación, ingresos del día y comparación con el día anterior.
- Tarifas por hora, día o mensualidad.
- Croquis editable de niveles y plazas.
- Operadores, solicitudes de parqueo y retiros de fondos.
- Reportes de los parqueos con mejor rendimiento.

### 👨‍💼 Operador de garita

Controla el acceso sin planillas.

- Escaneo de QR de entrada y salida.
- Registro de ingreso presencial con ticket.
- Estado de las plazas en tiempo real.
- Cierre de turno y arqueo de caja.

---

## Cómo se ve

| Pase digital | Panel del parqueo | Garita |
|---|---|---|
| <img src="docs/img/pase-qr.png" width="250" alt="Pase digital con QR"> | <img src="docs/img/panel-parqueo.png" width="250" alt="Panel del parqueo"> | <img src="docs/img/garita.png" width="250" alt="Garita y escaneo QR"> |

---

## Cómo está construido

| Pieza | Tecnología |
|---|---|
| App | Flutter 3.41 · Dart 3.11 |
| Diseño | Material Design 3 · tipografía Inter |
| Arquitectura | Clean Architecture · Feature-First · MVVM |
| Estado | Provider + ChangeNotifier |
| Red | Dio con interceptor de autenticación |
| Almacenamiento | SharedPreferences · Flutter Secure Storage |
| QR y animaciones | qr_flutter · Lottie |
| Plataformas | Android · iOS · Web · Linux · macOS · Windows |

La app está organizada por **dominios** (`auth`, `conductor`, `propietario`,
`operador`, `parking`, `vehicles`, `profile`…) y cada dominio separa sus capas
`domain`, `data` y `presentation`. El código compartido vive en `lib/core`.

La identidad visual es una sola: verde profundo `#004520`, verde brillante
`#006E2D` y azul `#00348F`, con espaciados y tipografía centralizados en
`lib/core/theme` y `lib/core/constants`.

---

## Ejecutar

### Requisitos

| Herramienta | Versión |
|---|---|
| Flutter | 3.41.7 |
| Dart | 3.11.5 |
| Java | 17 |
| Android SDK | 36 |

El detalle de Gradle, AGP, Kotlin, NDK y la instalación paso a paso está en
[docs/ENTORNO.md](docs/ENTORNO.md).

```bash
flutter pub get
flutter run
```

Para compilar la versión de Android:

```bash
flutter build apk --release
```

La API se configura al compilar:

```bash
flutter run --dart-define=API_BASE_URL=https://api.parkingo.bo/api
```

---

## Estructura

```
parkingo-app/
├── lib/
│   ├── core/            # tema, constantes, red, storage, widgets compartidos
│   └── features/        # un módulo por dominio de negocio
├── assets/              # imágenes, splash, animaciones y fuentes del logo
├── android/  ios/  web/  linux/  macos/  windows/
├── test/                # pruebas de registro, OTP y layout
└── docs/                # arquitectura, patrones, roadmap y bitácora
```

---

## Documentación

| Documento | Para qué sirve |
|---|---|
| [docs/README.md](docs/README.md) | Índice de toda la documentación |
| [docs/ARQUITECTURA.md](docs/ARQUITECTURA.md) | Capas, módulos y mapa real del código |
| [docs/PATRONES.md](docs/PATRONES.md) | Convenciones para seguir construyendo sin mezclar |
| [docs/CREDENCIALES_PRUEBA.md](docs/CREDENCIALES_PRUEBA.md) | Usuarios de demostración por rol |
| [docs/roadmap/](docs/roadmap/) | Planificación de API, web y móvil |

---

<p align="center">
  <strong>ParkinGo</strong> · Hecho en Santa Cruz de la Sierra 🇧🇴
</p>

<p align="center">
  Proyecto privado · ParkinGo Bolivia
</p>
