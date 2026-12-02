# PARKINGO · Plan de Integración Mobile (Flutter)

> Documento de seguimiento de la app Flutter `parkingo_app`.
> Cada tarea tiene checkbox, estado y campos de fecha para saber **cuándo empieza y cuándo termina**.

| Campo | Valor |
|---|---|
| Fecha de creación | 2026-11-06 |
| Última actualización | 2026-11-06 |
| Responsable | _(completar)_ |
| Estado global | 🟡 En progreso |
| Fecha objetivo de cierre | _(completar)_ |
| **Fecha real de cierre** | _(completar al terminar TODO)_ |
| Repositorio | `/home/diego/dev/parkingo_app` |
| Stack | Flutter 3.41 · Dart 3.11 · Provider · go_router · Dio · flutter_secure_storage |
| Backend | `http://<IP-LAN>:3000/api` (plan en `api.md`) |
| Web hermana | `/home/diego/dev/parkingo_web/parking-go-front` (plan en `web.md`) |

> **Nota de alcance:** este documento cubre **solo la app Flutter**. La web React y la API NestJS se planifican en sus propios documentos. La app **conserva su arquitectura actual** (`core/` + `features/<feature>/{data,domain,presentation}`); puede cambiar el diseño/UX, no la estructura por capas.

## Cómo usar este documento

1. Una tarea empieza cuando se le pone **Fecha inicio**; termina cuando se marca `[x]` y se pone **Fecha fin**.
2. No se cierra una fase sin cumplir su **Definición de Terminado (DoD)**.
3. Los IDs son estables: `MOB-P0-xx`, `MOB-Mx-xx`, `MOB-Pantalla-xx`.
4. Al final está el **Acta de cierre**.

### Leyenda

| Símbolo | Significado |
|---|---|
| 🟢 | Listo / conectado a API real |
| 🟡 | Funciona parcialmente o con mocks |
| 🔴 | Roto, simulado o dependiente de endpoint inexistente |
| ⚫ | No existe |
| `[ ]` | Pendiente |
| `[~]` | En progreso |
| `[x]` | Terminado |
| 🔒 | Bloqueado por la API (no se puede empezar) |

---

## Avance de implementación — Registro móvil (2026-11-06)

**Alcance autorizado:** Flutter. No modificar web ni API sin autorización explícita.

- Paso 1: correo y contraseña, mínimo de 6 caracteres y fuerza orientativa con la misma puntuación de la web.
- Paso 2: pantalla independiente con nombre, apellido y CI obligatorios; teléfono, sexo y fecha opcionales. El estado lo asigna la API.
- Roles de registro: DRIVER, HOST, PARKING_ADMIN. Operador creado por administración; GENERAL_ADMIN/SUPER_ADMIN fuera del autorregistro.
- HOST/PARKING_ADMIN: PDF obligatorio de hasta 10 MB, enviado como `document` en multipart. Dependencia móvil añadida: `file_picker`.
- Términos reales desde la API en diálogo con carga, error y reintento; lectura y checkbox explícito. Sin términos de respaldo inventados.
- Paso 3: OTP en pantalla independiente, código de 6 dígitos, error visible, bloqueo de solicitudes duplicadas, reenvío con espera de 60 segundos y confirmación al volver.
- Datos del formulario conservados en memoria al volver al paso 1. Correo de verificación pendiente guardado en almacenamiento seguro para retomar después de cerrar la app; nunca se persiste contraseña, OTP ni PDF.
- Tras verificar correo se vuelve a login con contraseña. El token de verify-otp no se usa para abrir automáticamente un panel; verificar correo no implica aprobar documentación.
- Errores HTTP (incluidas listas de validación) traducidos en la capa de datos. Pantallas nuevas con scroll, ancho máximo y Wrap donde corresponde.

**Validación realizada:** análisis de los archivos de auth/OTP/red/storage/tests sin incidencias; `flutter build bundle --no-pub --debug` correcto; 18 comprobaciones ejecutadas de reglas, serialización y límites PDF.

**Pendiente de validar:** suite `flutter test --no-pub test/auth/registration_test.dart` preparada, pero bloqueada aquí al abrir un socket local (`Operation not permitted`). No se han creado cuentas reales ni validado envío de correo/PDF contra la API. Falta prueba visual en dispositivo (teclado, texto grande, selector PDF) y recorrido real por cada rol. Estas tareas permanecen en progreso hasta esa comprobación.

**Dependencias del servidor observadas:** el backend controla correo desechable/MX, duplicados, intentos OTP, vencimiento, aprobación y permisos. Los riesgos de autenticación ya comunicados siguen pendientes de revisión por sus responsables; no se corrigen en Flutter ni se considera cerrada la seguridad global.

---

## 0. Respuesta corta: ¿hay que terminar toda la API para sincronizar web y app?

**No.** Sincronizar web y app **no** significa terminar los 51 endpoints. Significa que ambos clientes:

1. Consumen **la misma API** y por lo tanto **la misma BD** (no hay sincronización entre clientes).
2. Usan **los mismos contratos** (rutas, DTOs, envelopes, enums, errores).
3. No inventan datos cuando la API falla.

**Mínimo para que web y app queden sincronizadas:**

| Requisito | IDs API | Por qué |
|---|---|---|
| Catálogo público sin JWT | `API-P0-09`, `API-E6-01` | Sin esto el modo invitado y el catálogo del conductor no existen |
| Login rechaza no verificado | `API-P0-01`, `API-E1-05` | Evita sesiones de usuarios que no completaron OTP |
| OTP pasa `PENDING_APPROVAL → ACTIVE` | `API-P0-02`, `API-E1-04` | Sin esto HOST/PARKING_ADMIN quedan en limbo |
| `GET /reservas/:id` con `@Roles` | `API-P0-07`, `API-E8-05` | Detalle de ticket sin fuga entre conductores |
| Envelope y errores unificados | `API-P-01`, `API-P-06` | Web y app parsean igual |
| Catálogo con `espacios[]` estable | `API-C-05` (web) | La app también necesita elegir espacio |

**La API completa solo es obligatoria para la fase M5** (pagos, QR firmado, check-in/out y garita), porque esos endpoints **no existen** (`API-GAP-01`, `API-GAP-03`, `API-GAP-04`, `API-GAP-05`).

**Orden recomendado:** cerrar los P0 compartidos → M0 infra → M1 auth → M2 catálogo → M3 vehículos → M4 reservas → M6 calificaciones → M7 paneles → M5 cuando la API tenga pagos/QR → M8 hardening.

---

## 1. Regla de sincronización web ↔ app

### 1.1 Qué significa "sincronizados"

```
                    ┌──────────────────┐
                    │  parkingo-api    │  ← única fuente de verdad
                    │  NestJS + Prisma │
                    └────────┬─────────┘
                             │  misma BD PostgreSQL
              ┌──────────────┴──────────────┐
              │                             │
      ┌───────▼────────┐           ┌────────▼────────┐
      │  Web React     │           │  App Flutter    │
      │ parking-go-front│          │  parkingo_app   │
      └────────────────┘           └─────────────────┘
```

- **No existe** un canal de sincronización web ↔ app.
- Si la web crea una reserva, la app la ve en la siguiente consulta a la API.
- Si la app registra un vehículo, la web lo ve al refrescar.
- El estado compartido es **la BD**, no el cliente.

### 1.2 Reglas no negociables

1. **Contrato primero:** si un dato no viene de la API, no se muestra como si existiera.
2. **Prohibido el fallback silencioso:** si la API falla, la app muestra error/vacío, nunca datos inventados.
3. **Sin endpoints exclusivos de mobile:** si falta un campo, se arregla en la API y lo consumen ambos clientes.
4. **Un solo envelope por tipo de respuesta:** documentado en la sección 7.
5. **Mismos enums:** la app mapea los valores exactos del backend (`PENDIENTE_PAGO`, `CONFIRMADA`, `EN_CURSO`, `COMPLETADA`, `CANCELADA`).
6. **Misma zona horaria:** `America/La_Paz` para mostrar; ISO 8601 para enviar/recibir.
7. **El backend no se adapta a la app con parches:** los cambios de contrato se registran en `api.md` y se aplican a ambos clientes.

### 1.3 Paridad mínima por capacidad

| Capacidad | Web (IDs) | App (IDs) | API (IDs) |
|---|---|---|---|
| Login / registro / OTP | `WEB-A-01..04` | `MOB-M1` | `API-E1` |
| Catálogo y búsqueda | `WEB-D-01..03` | `MOB-M2` | `API-E6` |
| Detalle (tarifas, servicios, horarios, fotos) | `WEB-D-05` | `MOB-M2` | `API-E6-02` |
| Croquis por nivel | `WEB-D-06` | `MOB-M2` | `API-E6-03` |
| Vehículos | `WEB-D-20..24` | `MOB-M3` | `API-E7` |
| Cotizar / crear reserva | `WEB-D-10..12` | `MOB-M4` | `API-E8` |
| Historial / detalle / cancelar | `WEB-D-14, D-30, D-31` | `MOB-M4` | `API-E8` |
| Reseñas | `WEB-D-32..34` | `MOB-M6` | `API-E9` |
| Parking Admin | `WEB-PA-01..08` | `MOB-M7` | `API-E2/E3/E4/E5` |
| Operador de garita | `WEB-O-01..04` | `MOB-M7` / `MOB-M5` | `API-E5` |
| General Admin | `WEB-GA-01..07` | `MOB-M7` | `API-E2/E10` |
| Pagos / QR firmado / check-in-out | `WEB-D-13, D-16` 🔒 | `MOB-M5` 🔒 | `API-E4/E5` |

### 1.4 Si falta un campo o endpoint

| Situación | Acción correcta | Acción prohibida |
|---|---|---|
| Falta un campo en el catálogo | Agregarlo al DTO de la API y consumirlo en web + app | Hardcodearlo en la app |
| Un endpoint devuelve otro envelope | Corregir API o documentar el mapeo en ambos clientes | Parsear "a la defensiva" con `try/catch` que oculta el error |
| El endpoint no existe (pagos, QR, garita) | Marcar la pantalla como bloqueada y no publicarla | Simular el flujo con datos locales |
| El backend devuelve 500 | Mostrar error reintentable | Mostrar datos de ejemplo |

---

## 2. Estado actual de la app

| Módulo / capa | Estado | Qué hay de verdad | Qué falta / qué es falso |
|---|---|---|---|
| `core/config` | 🟡 | `ApiConfig` con `API_BASE_URL` por `dart-define` | IP LAN por defecto; faltan endpoints del resto de módulos |
| `core/network` | 🟡 | `DioClient` + `ApiInterceptor` (Bearer + limpia sesión en 401) | Sin mapeo de errores, sin envelope decoder, sin refresh |
| `core/storage` | 🟢 | `SecureStorage` (token + usuario) | Solo guarda token; falta rol/tenant/id |
| Auth (login) | 🟡 | Login HTTP + token seguro + destino por rol | Pendiente prueba real y sesión completa |
| Auth (registro) | 🟡 | Dos pasos, datos reales, términos y PDF multipart | Pendiente prueba real por rol |
| OTP | 🟡 | Verificación/reenvío, errores, retomar y retorno a login | Pendiente prueba real; aprobación documental depende del servidor |
| Catálogo | 🔴 | `explorar_tab.dart` con lista `_parqueos` hardcodeada | Sin llamada a `/estacionamientos/catalogo` |
| Detalle de parqueo | 🔴 | UI completa (1837 líneas) | Datos de ejemplo; no usa tarifas/servicios/croquis reales |
| Búsqueda / filtros | 🔴 | UI completa (`buscar_tab.dart`) | Filtra sobre mocks |
| Vehículos | 🔴 | UI completa (`vehiculos_tab`, `mis_vehiculos_page`, `registrar_vehiculo_page`) | Sin CRUD real |
| Reservas | 🔴 | UI completa (`mis_reservas_tab`, `reserva_exitosa_page`) | Sin cotizar/crear/cancelar contra la API |
| Pago / QR | 🔴 | `pago_qr_page.dart` (751 líneas) | No existe endpoint de pagos ni QR firmado |
| Calificaciones | 🔴 | Pantallas de reseña | Sin llamadas a `/calificaciones` |
| Propietario / Parking Admin | ⚫ | Placeholder de 34 líneas | Sin panel real |
| Operador | ⚫ | Placeholder + `presential_entry_page` | Sin check-in/out ni reservas del estacionamiento |
| Admin general | ⚫ | Placeholder de 34 líneas | Sin usuarios, roles, tenants ni reportes |
| Navegación | 🟡 | `Navigator` + `MaterialPageRoute`; `go_router` está en `pubspec.yaml` pero no cableado | Sin guards por rol ni deep links |
| Pruebas | 🟡 | Suite auth de reglas, repositorio y widgets preparada | Ejecución widget bloqueada por entorno; falta E2E real |

### Deuda técnica prioritaria (P0 mobile)

| ID | Problema | Archivo | Estado |
|---|---|---|---|
| MOB-P0-01 | Login HTTP implementado, pendiente prueba real | `lib/features/auth/presentation/pages/auth_page.dart` | [ ] |
| MOB-P0-02 | Catálogo hardcodeado (`_parqueos`) | `lib/features/conductor/presentation/widgets/explorar_tab.dart` | [ ] |
| MOB-P0-03 | Vehículos mock | `lib/features/conductor/presentation/pages/mis_vehiculos_page.dart`, `widgets/vehiculos_tab.dart` | [ ] |
| MOB-P0-04 | `baseUrl` con IP LAN fija por defecto | `lib/core/config/api_config.dart` | [ ] |
| MOB-P0-05 | Registro con datos reales implementado, pendiente prueba real | `lib/features/auth/presentation/pages/auth_page.dart` | [ ] |
| MOB-P0-06 | No hay mapeo de errores de API a UI | `lib/core/network/` | [ ] |
| MOB-P0-07 | No hay sesión persistida con rol/tenant | `lib/core/storage/secure_storage.dart` | [ ] |
| MOB-P0-08 | No hay guards de navegación por rol | `lib/main.dart` / `core/navigation/` | [ ] |

**Fecha inicio:** ____ · **Fecha fin:** ____

---

## 3. Arquitectura que se conserva

### 3.1 Estructura de carpetas (no cambiar)

```
lib/
├── core/
│   ├── config/          # ApiConfig, endpoints, flags
│   ├── constants/       # AppConstants, textos, enums de UI
│   ├── navigation/      # rutas y guards
│   ├── network/         # DioClient, interceptores, envelope, failures
│   ├── storage/         # SecureStorage, preferencias
│   ├── theme/           # AppColors, AppTypography, AppTheme
│   ├── utils/           # formateadores, validadores
│   └── widgets/         # widgets compartidos
└── features/
    └── <feature>/
        ├── data/
        │   ├── datasources/   # llamadas HTTP (Dio)
        │   ├── models/        # DTOs (fromJson/toJson)
        │   └── repositories/  # implementación del repositorio
        ├── domain/
        │   ├── entities/      # modelos de dominio
        │   └── repositories/  # contratos abstractos
        └── presentation/
            ├── pages/         # pantallas
            ├── widgets/       # widgets de la feature
            └── providers/     # ChangeNotifier / estado
```

### 3.2 Responsabilidades por capa

| Capa | Puede | No puede |
|---|---|---|
| `presentation` | Consumir providers, mostrar estados, navegar | Importar `Dio` ni `fromJson` |
| `domain` | Entidades + contratos abstractos + reglas puras | Importar Flutter, Dio o JSON |
| `data/datasources` | Llamar a la API con `Dio` y devolver JSON | Conocer widgets |
| `data/models` | `fromJson` / `toJson` | Contener lógica de negocio |
| `data/repositories` | Mapear DTO → entidad y traducir errores | Mostrar UI |

### 3.3 Reglas de implementación

1. **Un datasource por módulo**, no un archivo gigante.
2. **Un repository por módulo** con interfaz en `domain/`.
3. **Estados explícitos:** `initial`, `loading`, `success`, `empty`, `error`.
4. **Errores tipados:** `AppFailure { code, message, statusCode }`; nunca mostrar `DioException` crudo.
5. **Sin `any`/`dynamic` en modelos:** todos los DTOs tipados.
6. **Sin lógica de negocio en widgets:** precios, disponibilidad y estados se calculan en la API/dominio.
7. **Sin datos mock en rutas de producción:** los mocks solo viven en `test/` o detrás de un flag `DEMO_MODE` explícito.
8. **Navegación:** mantener `Navigator` donde ya funciona; migrar a `go_router` solo en M0/M8 si no rompe flujos.

### 3.4 Convención de nombres

| Elemento | Convención | Ejemplo |
|---|---|---|
| Archivo | `snake_case` | `catalogo_remote_datasource.dart` |
| Clase | `PascalCase` | `CatalogoRemoteDataSource` |
| Modelo DTO | sufijo `Model` o `Dto` | `EstacionamientoModel` |
| Entidad | sin sufijo | `Estacionamiento` |
| Repositorio | `XxxRepository` (domain) / `XxxRepositoryImpl` (data) | `ReservaRepositoryImpl` |
| Provider | `XxxProvider` | `CatalogoProvider` |

---

## 4. Dependencias API por fase mobile

| Fase mobile | Necesita de la API | ¿Puede empezar hoy? |
|---|---|---|
| M0 — Infra | Nada (solo auth para probar) | 🟢 Sí |
| M1 — Auth | `API-E1` + `API-P0-01/02` | 🟡 Parcial: login/registro/OTP existen; P0 pendientes |
| M2 — Catálogo | `API-E6` + `API-P0-09` | 🔴 Bloqueada hasta hacer público el catálogo |
| M3 — Vehículos | `API-E7` | 🟢 Sí (endpoints existen) |
| M4 — Reservas | `API-E8` + `API-P0-07` | 🟡 Parcial: crear/leer/cancelar existen; falta `@Roles` y transiciones |
| M5 — Pagos/QR/Garita | `API-E4`/`API-E5` + `API-GAP-01/03/04/05/06` | 🔒 No: los endpoints no existen |
| M6 — Calificaciones | `API-E9` | 🟡 Existe; falta validar reserva `COMPLETADA` |
| M7 — Paneles | `API-E2/E3/E4/E5/E10` | 🟡 Parcial: endpoints existen; faltan permisos y reportes reales |
| M8 — Hardening | Estabilidad de todos | 🟡 Al final |

**Regla:** si la fase está 🔒, no se escribe UI que simule el flujo. Se deja la pantalla con un estado "Próximamente" o se oculta.

---

## 5. Matriz endpoint → pantalla

### 5.1 Auth y cuenta

| Método | Endpoint | Pantalla / widget | Fase | Rol |
|---|---|---|---|---|
| POST | `/api/auth/register` | `AuthPage` (modo registro) → OTP | M1 | público |
| POST | `/api/auth/login` | `AuthPage` (modo login) | M1 | público |
| POST | `/api/auth/verify-otp` | `OtpVerificationPage` | M1 | público |
| POST | `/api/auth/resend-otp` | `OtpVerificationPage` | M1 | público |
| GET | `/api/configuracion/terminos-condiciones` | `AuthPage` (términos) | M1 | público |
| PATCH | `/api/usuarios/:id` | `perfil_tab.dart` | M1 / M7 | dueño / admin |

### 5.2 Catálogo y detalle

| Método | Endpoint | Pantalla / widget | Fase | Rol |
|---|---|---|---|---|
| GET | `/api/estacionamientos/catalogo` | `explorar_tab`, `buscar_tab`, `guest_home_page` | M2 | público (hoy exige JWT) |
| GET | `/api/estacionamientos/:id/tarifas` | `detalle_parqueo_page` | M2 | driver |
| GET | `/api/estacionamientos/:id/servicios` | `detalle_parqueo_page` | M2 | driver |
| GET | `/api/estacionamientos/:estacionamientoId/niveles/:nivelId/croquis` | `detalle_parqueo_page` (mapa) | M2 | driver |
| GET | `/api/calificaciones/estacionamiento/:id` | `detalle_parqueo_page` (reseñas) | M6 | todos |

> El catálogo ya devuelve `espacios[]` (id, `codigoEspacio`, `tipo`, `nivel`, `nivelId`, `estado`). La app puede usarlo para disponibilidad, pero **debe tolerar que venga vacío** (ver `API-C-05` del roadmap web).

### 5.3 Vehículos

| Método | Endpoint | Pantalla / widget | Fase | Rol |
|---|---|---|---|---|
| POST | `/api/vehiculos` | `registrar_vehiculo_page` | M3 | DRIVER |
| GET | `/api/vehiculos/mis-vehiculos` | `vehiculos_tab`, `mis_vehiculos_page`, selector de reserva | M3 | DRIVER |
| PATCH | `/api/vehiculos/:id/predeterminado` | `vehiculos_tab` | M3 | DRIVER |
| DELETE | `/api/vehiculos/:id` | `vehiculos_tab` | M3 | DRIVER |

### 5.4 Reservas

| Método | Endpoint | Pantalla / widget | Fase | Rol |
|---|---|---|---|---|
| POST | `/api/reservas/cotizar` | `detalle_parqueo_page` → resumen de reserva | M4 | DRIVER / PARKING_OPERATOR |
| POST | `/api/reservas` | `detalle_parqueo_page` → `reserva_exitosa_page` | M4 | DRIVER / PARKING_OPERATOR |
| GET | `/api/reservas/mis-reservas` | `mis_reservas_tab`, `pases_tab` | M4 | DRIVER |
| GET | `/api/reservas/:id` | `pago_qr_page` / detalle de ticket | M4 | dueño o admin (hoy sin `@Roles`) |
| PATCH | `/api/reservas/:id/cancelar` | `mis_reservas_tab` | M4 | DRIVER |

### 5.5 Calificaciones

| Método | Endpoint | Pantalla / widget | Fase | Rol |
|---|---|---|---|---|
| POST | `/api/calificaciones` | pantalla de reseña post-reserva | M6 | DRIVER |
| GET | `/api/calificaciones/mis-resenas` | `perfil_tab` / historial de reseñas | M6 | DRIVER |
| GET | `/api/calificaciones/tenant` | panel propietario | M6 / M7 | PARKING_ADMIN / HOST |

### 5.6 Propietario / Parking Admin

| Método | Endpoint | Pantalla | Fase | Rol |
|---|---|---|---|---|
| POST | `/api/estacionamientos` | registro de estacionamiento (multipart) | M7 | PARKING_ADMIN / HOST |
| GET | `/api/estacionamientos/me` | dashboard del parqueo | M7 | PARKING_ADMIN / HOST |
| PUT | `/api/estacionamientos/me/horarios` | configuración de horarios | M7 | PARKING_ADMIN / HOST |
| POST / DELETE | `/api/estacionamientos/me/fotos`, `/fotos/:fotoId` | galería | M7 | PARKING_ADMIN / HOST |
| POST / GET / DELETE | `/api/estacionamientos/me/niveles` | niveles | M7 | PARKING_ADMIN / HOST |
| POST / GET / PATCH / DELETE | `/api/estacionamientos/me/espacios` | espacios | M7 | PARKING_ADMIN / HOST |
| POST / GET / PATCH / DELETE | `/api/estacionamientos/me/tarifas` | tarifas | M7 | PARKING_ADMIN / HOST |
| POST / GET / PATCH / DELETE | `/api/estacionamientos/me/servicios` | servicios extra | M7 | PARKING_ADMIN / HOST |
| GET / PUT | `/api/estacionamientos/me/niveles/:nivelId/croquis` | croquis | M7 | PARKING_ADMIN / HOST |
| POST | `/api/estacionamientos/me/niveles/:nivelId/croquis/fondo-imagen` | fondo del croquis | M7 | PARKING_ADMIN / HOST |
| GET / POST / DELETE | `/api/estacionamientos/:id/operadores*` | operadores | M7 | PARKING_ADMIN / HOST |
| GET | `/api/reservas/estacionamiento/:id` | reservas del parqueo | M7 | PARKING_ADMIN / HOST / OPERATOR |
| GET | `/api/calificaciones/tenant` | reseñas del tenant | M7 | PARKING_ADMIN / HOST |

### 5.7 Operador

| Método | Endpoint | Pantalla | Fase | Rol |
|---|---|---|---|---|
| GET | `/api/reservas/estacionamiento/:id` | `operador_panel_page` | M7 | PARKING_OPERATOR |
| POST | `/api/reservas` con `clienteId` | `presential_entry_page` (ingreso en ventanilla) | M7 | PARKING_OPERATOR |
| POST | `/api/reservas/:id/qr` | `pago_qr_page` (validar QR) | M5 🔒 | PARKING_OPERATOR |
| POST | `/api/reservas/check-in` | garita | M5 🔒 | PARKING_OPERATOR |
| POST | `/api/reservas/check-out` | garita | M5 🔒 | PARKING_OPERATOR |

### 5.8 Admin general

| Método | Endpoint | Pantalla | Fase | Rol |
|---|---|---|---|---|
| GET | `/api/admin/estacionamientos` | `admin_dashboard_page` | M7 | GENERAL_ADMIN / SUPER_ADMIN |
| PATCH | `/api/admin/estacionamientos/:id/aprobar` | aprobaciones | M7 | GENERAL_ADMIN / SUPER_ADMIN |
| PATCH | `/api/admin/estacionamientos/:id/rechazar` | aprobaciones | M7 | GENERAL_ADMIN / SUPER_ADMIN |
| PATCH | `/api/admin/estacionamientos/:id/inhabilitar` | aprobaciones | M7 | GENERAL_ADMIN / SUPER_ADMIN |
| GET / POST / PATCH / DELETE | `/api/usuarios*` | usuarios | M7 | GENERAL_ADMIN / SUPER_ADMIN |
| GET / POST / PATCH / DELETE | `/api/roles*` | roles | M7 | SUPER_ADMIN |
| GET | `/api/permissions` | roles y permisos | M7 | autenticado |
| GET / POST / PATCH / DELETE | `/api/tenants*` | tenants | M7 | admin |
| GET | `/api/reports/general` | reportes | M7 | SUPER_ADMIN (a definir) |

### 5.9 Bloqueados por la API (no implementar todavía)

| Endpoint propuesto | Módulo mobile | Bloqueo |
|---|---|---|
| `/api/pagos/*` | M5 | `API-GAP-01` |
| `/api/reservas/:id/qr` | M5 | `API-GAP-03` |
| `/api/reservas/check-in` | M5 | `API-GAP-04` |
| `/api/reservas/check-out` | M5 | `API-GAP-04` |
| `/api/garita/*` | M5 | `API-GAP-04` |
| `/api/reports/export` | M7 | `API-GAP-11` |
| Aprobación/rechazo documental | M1 / M7 | `API-GAP-08` |
| Foto de perfil | M1 | `API-GAP-10` |
| Recuperar contraseña | M1 | ⚫ no existe |

---

## 6. Fases de integración

> Dependencia general: **M0 → M1 → M2 → M3 → M4 → (M6 ∥ M7) → M5 → M8**.
> M5 no puede adelantarse aunque haya UI lista: el backend no tiene pagos ni QR.

### Fase M0 — Infraestructura de red y sesión

**Depende de:** nada.
**Objetivo:** una sola forma de llamar a la API, manejar token, errores y sesión.

- [ ] **MOB-M0-01** `ApiConfig` por entorno (`--dart-define=API_BASE_URL`) sin IP fija como default de producción
- [ ] **MOB-M0-02** Endpoints centralizados por módulo (`auth`, `catalogo`, `vehiculos`, `reservas`, `calificaciones`, `admin`)
- [ ] **MOB-M0-03** `DioClient` con `baseUrl`, timeouts y headers únicos
- [ ] **MOB-M0-04** `ApiInterceptor`: adjuntar `Bearer` desde `SecureStorage`
- [ ] **MOB-M0-05** `ApiInterceptor`: en 401 limpiar sesión y navegar a login (sin loop)
- [ ] **MOB-M0-06** `AppFailure` + mapper `DioException → AppFailure` (`statusCode`, `code`, `message`)
- [ ] **MOB-M0-07** Decoder de envelope tolerante (`{success,message,data}`, `{data}`, respuesta cruda) **documentado**
- [ ] **MOB-M0-08** `SessionStorage` con `token`, `userId`, `role`, `tenantId`
- [ ] **MOB-M0-09** `SessionProvider` global (restaurar sesión al abrir la app)
- [ ] **MOB-M0-10** Guards de navegación por rol (`DRIVER`, `HOST`, `PARKING_ADMIN`, `PARKING_OPERATOR`, `GENERAL_ADMIN`, `SUPER_ADMIN`)
- [ ] **MOB-M0-11** Utilidades de fecha/hora en `America/La_Paz` (mostrar) e ISO 8601 (enviar)
- [ ] **MOB-M0-12** Logging solo en debug, sin imprimir tokens

**DoD:** una llamada de prueba a `/auth/login` guarda token + rol; al reiniciar la app la sesión se restaura; un 401 limpia la sesión y vuelve al login.

| Fecha inicio | Fecha fin |
|---|---|
| | |

---

### Fase M1 — Auth real y onboarding

**Depende de:** M0 · **API:** `API-E1`, `API-P0-01`, `API-P0-02`.

- [~] **MOB-M1-01** Reemplazar `MockCredentials` por `POST /auth/login`
- [ ] **MOB-M1-02** Guardar `token`, `user.id`, `user.role`, `roleId` desde la respuesta de login
- [~] **MOB-M1-03** Navegar según `role` real (conductor, propietario, operador, admin) y no por selector mock
- [~] **MOB-M1-04** Registro DRIVER con campos reales (nombre, apellido, CI, email, password, teléfono, género, fecha de nacimiento)
- [~] **MOB-M1-05** Registro HOST / PARKING_ADMIN con `multipart/form-data` y PDF obligatorio
- [~] **MOB-M1-06** Aceptación de términos con `GET /configuracion/terminos-condiciones`
- [~] **MOB-M1-07** OTP: verificar, reenviar, contar intentos y mostrar errores reales
- [~] **MOB-M1-08** Tras OTP: leer rol y decidir si va a home o a "cuenta pendiente de aprobación" (`PENDING_APPROVAL` → `ACTIVE`)
- [ ] **MOB-M1-09** Logout: borrar token + usuario y volver a login
- [~] **MOB-M1-10** Recuperar contraseña: dejar pantalla informativa 🔒 hasta que exista endpoint
- [~] **MOB-M1-11** Mostrar mensajes de error del backend (no genéricos)
- [ ] **MOB-M1-12** Validar que un usuario `isVerified=false` no pueda entrar

**DoD:** los 6 roles pueden iniciar sesión con datos reales; el registro DRIVER termina en OTP y luego en home; HOST/PARKING_ADMIN con PDF quedan en `PENDING_APPROVAL`; reiniciar la app mantiene la sesión; logout la borra.

| Fecha inicio | Fecha fin |
|---|---|
| | |

---

### Fase M2 — Catálogo y modo invitado

**Depende de:** M0, M1 · **API:** `API-E6`, `API-P0-09` (bloqueante).

- [ ] **MOB-M2-01** Modelo `EstacionamientoCatalogo` (incluye `espacios[]`, `tarifas[]`, `serviciosExtras[]`, `horarios[]`, `fotos[]`)
- [ ] **MOB-M2-02** `CatalogoRemoteDataSource` + `CatalogoRepository`
- [ ] **MOB-M2-03** `GET /estacionamientos/catalogo` con estados loading / empty / error
- [ ] **MOB-M2-04** Reemplazar `_parqueos` hardcodeado en `explorar_tab`
- [ ] **MOB-M2-05** `buscar_tab` con búsqueda y filtros sobre datos reales
- [ ] **MOB-M2-06** `detalle_parqueo_page` con tarifas, servicios, horarios y fotos reales
- [ ] **MOB-M2-07** Croquis por nivel (`GET .../croquis`) y selección de espacio
- [ ] **MOB-M2-08** `guest_home_page` funcionando sin token (depende de `API-P0-09`)
- [ ] **MOB-M2-09** Mostrar disponibilidad real y tolerar `espacios: []`
- [ ] **MOB-M2-10** Paginación/filtros de servidor cuando exista `API-E6-04`
- [ ] **MOB-M2-11** Quitar cualquier fallback inventado del catálogo

**DoD:** un invitado sin token ve el catálogo real; un conductor ve el detalle con tarifas/servicios/croquis tomados de la BD; si la API falla se ve error, no parqueos inventados.

| Fecha inicio | Fecha fin |
|---|---|
| | |

---

### Fase M3 — Vehículos

**Depende de:** M1 · **API:** `API-E7`.

- [ ] **MOB-M3-01** Modelo `Vehiculo` (`id`, `tipo`, `placa`, `modelo`, `color`, `esPredeterminado`)
- [ ] **MOB-M3-02** `VehiculoRemoteDataSource` + `VehiculoRepository`
- [ ] **MOB-M3-03** Listar desde `GET /vehiculos/mis-vehiculos` en `vehiculos_tab` y `mis_vehiculos_page`
- [ ] **MOB-M3-04** Crear desde `registrar_vehiculo_page` con `POST /vehiculos`
- [ ] **MOB-M3-05** Marcar predeterminado con `PATCH /vehiculos/:id/predeterminado`
- [ ] **MOB-M3-06** Eliminar con confirmación (`DELETE /vehiculos/:id`)
- [ ] **MOB-M3-07** Validar placa (`^[A-Z0-9\-\s]{3,12}$`) y mostrar 409 de duplicado
- [ ] **MOB-M3-08** Selector de vehículo en el flujo de reserva
- [ ] **MOB-M3-09** Quitar los vehículos mock

**DoD:** crear, listar, marcar predeterminado y eliminar se reflejan en la BD; al reabrir la app persisten; nunca se muestran vehículos que el usuario no registró.

| Fecha inicio | Fecha fin |
|---|---|
| | |

---

### Fase M4 — Reservas

**Depende de:** M2, M3 · **API:** `API-E8`, `API-P0-07`.

- [ ] **MOB-M4-01** Modelos `Cotizacion`, `Reserva`, `DetalleReserva`, `ServicioExtraReserva`
- [ ] **MOB-M4-02** `ReservaRemoteDataSource` + `ReservaRepository`
- [ ] **MOB-M4-03** `POST /reservas/cotizar` y mostrar desglose (base + extras)
- [ ] **MOB-M4-04** `POST /reservas` con `estacionamientoId`, `modalidad`, `clienteId?` y `espacios[]`
- [ ] **MOB-M4-05** `reserva_exitosa_page` con datos reales (código, total, estado)
- [ ] **MOB-M4-06** `GET /reservas/mis-reservas` en `mis_reservas_tab` y `pases_tab`
- [ ] **MOB-M4-07** `GET /reservas/:id` para el detalle del ticket (no filtrar el historial)
- [ ] **MOB-M4-08** `PATCH /reservas/:id/cancelar` con confirmación y manejo de error
- [ ] **MOB-M4-09** Manejar 400 (fechas), 403 (ownership), 409 (colisión) con mensajes claros
- [ ] **MOB-M4-10** Mapear todos los estados: `PENDIENTE_PAGO`, `CONFIRMADA`, `EN_CURSO`, `COMPLETADA`, `CANCELADA`
- [ ] **MOB-M4-11** Eliminar cualquier reserva fabricada o cancelación simulada
- [ ] **MOB-M4-12** Mostrar el QR **solo como texto** mientras no exista QR firmado (`API-GAP-03`)

**DoD:** cotizar → crear → ver en historial → abrir detalle → cancelar afecta realmente la BD; los errores del backend se ven; no se simula éxito.

| Fecha inicio | Fecha fin |
|---|---|
| | |

---

### Fase M5 — Pagos, QR firmado y garita 🔒

**Depende de:** M4 · **API:** `API-E4`, `API-E5`, `API-GAP-01/03/04/05/06`.
**Estado:** **BLOQUEADA**. No empezar hasta que la API tenga los endpoints.

- [ ] **MOB-M5-01** 🔒 Crear intención de pago (`POST /pagos/intencion` — no existe)
- [ ] **MOB-M5-02** 🔒 Confirmar pago y pasar a `CONFIRMADA` (`API-GAP-01`)
- [ ] **MOB-M5-03** 🔒 Generar/leer QR firmado (`API-GAP-03`)
- [ ] **MOB-M5-04** 🔒 Validar QR en garita (operador)
- [ ] **MOB-M5-05** 🔒 Check-in / check-out (`API-GAP-04`)
- [ ] **MOB-M5-06** 🔒 Liberar espacio automáticamente (`API-GAP-05`)
- [ ] **MOB-M5-07** 🔒 Liberar reservas vencidas (`API-GAP-06`)
- [ ] **MOB-M5-08** 🔒 Pantalla `pago_qr_page` real (hoy 100 % maqueta)

**DoD:** reserva `PENDIENTE_PAGO` → pagar → `CONFIRMADA` → QR válido → check-in → check-out → espacio liberado, todo contra la API.

| Fecha inicio | Fecha fin |
|---|---|
| | |

---

### Fase M6 — Calificaciones

**Depende de:** M4 · **API:** `API-E9`.

- [ ] **MOB-M6-01** Modelo `Calificacion` + summary (`promedio`, `total`, distribución)
- [ ] **MOB-M6-02** `CalificacionRemoteDataSource` + `CalificacionRepository`
- [ ] **MOB-M6-03** Crear reseña con `POST /calificaciones` (solo reserva `COMPLETADA`)
- [ ] **MOB-M6-04** `GET /calificaciones/mis-resenas` en perfil / historial
- [ ] **MOB-M6-05** `GET /calificaciones/estacionamiento/:id` en el detalle
- [ ] **MOB-M6-06** Impedir doble reseña y mostrar errores del backend
- [ ] **MOB-M6-07** `GET /calificaciones/tenant` para el panel del propietario

**DoD:** solo se puede calificar una reserva propia y completada, una vez; las reseñas se ven en el detalle y en el panel del tenant.

| Fecha inicio | Fecha fin |
|---|---|
| | |

---

### Fase M7 — Paneles Propietario / Operador / Admin

**Depende de:** M1, M3, M4 · **API:** `API-E2`, `API-E3`, `API-E4`, `API-E5`, `API-E10`.

#### M7.A Propietario / Parking Admin

- [ ] **MOB-M7-01** Dashboard con `GET /estacionamientos/me`
- [ ] **MOB-M7-02** Registro/edición del estacionamiento (`POST /estacionamientos`, multipart)
- [ ] **MOB-M7-03** Horarios (`PUT /me/horarios`)
- [ ] **MOB-M7-04** Fotos (`POST /me/fotos`, `DELETE /me/fotos/:fotoId`)
- [ ] **MOB-M7-05** Niveles, espacios, tarifas y servicios (CRUD)
- [ ] **MOB-M7-06** Croquis + fondo (`GET/PUT .../croquis`, `POST .../fondo-imagen`)
- [ ] **MOB-M7-07** Operadores (listar, disponibles, asignar, desasignar)
- [ ] **MOB-M7-08** Reservas del parqueo (`GET /reservas/estacionamiento/:id`)
- [ ] **MOB-M7-09** Reseñas del tenant (`GET /calificaciones/tenant`)

#### M7.B Operador

- [ ] **MOB-M7-10** Panel con reservas del estacionamiento
- [ ] **MOB-M7-11** Ingreso presencial (`POST /reservas` con `clienteId`)
- [ ] **MOB-M7-12** Ocultar check-in/check-out y QR hasta M5

#### M7.C Admin general / Super admin

- [ ] **MOB-M7-13** Solicitudes de estacionamiento (`GET /admin/estacionamientos`)
- [ ] **MOB-M7-14** Aprobar / rechazar / inhabilitar
- [ ] **MOB-M7-15** Usuarios (CRUD)
- [ ] **MOB-M7-16** Roles y permisos
- [ ] **MOB-M7-17** Tenants (CRUD, baja, horarios)
- [ ] **MOB-M7-18** Reportes (`GET /reports/general`) cuando `API-E10` esté listo
- [ ] **MOB-M7-19** Ocultar acciones según el rol real (no según mock)

**DoD:** cada rol ve y opera únicamente lo que la API le permite; un 403 se muestra como "sin permiso"; no hay placeholders de 34 líneas en rutas reales.

| Fecha inicio | Fecha fin |
|---|---|
| | |

---

### Fase M8 — Hardening, pruebas y release

**Depende de:** M0–M7 (M5 puede quedar fuera del release si sigue bloqueada).

- [ ] **MOB-M8-01** `flutter analyze` sin errores (warnings/infos permitidos)
- [ ] **MOB-M8-02** Tests unitarios de modelos y mappers
- [ ] **MOB-M8-03** Tests de providers (loading / success / empty / error)
- [ ] **MOB-M8-04** Test de integración del flujo crítico: login → catálogo → reserva → cancelar
- [ ] **MOB-M8-05** Manejo de red lenta/offline y reintentos
- [ ] **MOB-M8-06** Estados vacíos y de error en todas las pantallas
- [ ] **MOB-M8-07** Deep links / rutas por rol (si se migra a `go_router`)
- [ ] **MOB-M8-08** Build release Android (firma, iconos, splash, `INTERNET`)
- [ ] **MOB-M8-09** Build release iOS (si aplica)
- [ ] **MOB-M8-10** Revisar que no queden mocks ni IPs fijas
- [ ] **MOB-M8-11** Actualizar este documento y el `README.md` de docs

**DoD:** build release instalable, sin mocks, con el flujo crítico probado contra la API real y errores controlados.

| Fecha inicio | Fecha fin |
|---|---|
| | |

---

## 7. Contrato compartido (web + app)

### 7.1 Envelopes reales

| Módulo | Forma actual | Decisión |
|---|---|---|
| Auth | `{ success, message, data: { token, user } }` | Mantener; documentar |
| Configuración / términos | envelope propio | Unificar a `{ data }` (`API-P-01`) |
| Resto (catálogo, vehículos, reservas) | respuesta cruda (array u objeto) | Documentar por endpoint hasta unificar |
| Admin / usuarios / roles | `{ data }` | Mantener y tipar |

**Regla mobile:** cada datasource declara explícitamente qué envelope espera. No usar un decoder "adivinador" global.

### 7.2 Respuesta de auth

```json
{
  "success": true,
  "message": "Login exitoso",
  "data": {
    "token": "<JWT>",
    "user": {
      "id": "uuid",
      "email": "user@ejemplo.com",
      "firstName": "Nombre",
      "lastName": "Apellido",
      "role": "DRIVER",
      "roleId": "uuid",
      "ci": "1234567",
      "gender": "M",
      "phone": "+59170000000"
    }
  }
}
```

- `verify-otp` agrega `isVerified: true`.
- `login` **hoy no devuelve `isVerified`**; se corrige en `API-P0-01`.

### 7.3 Enums que la app debe mapear

| Enum | Valores |
|---|---|
| `EstadoReserva` | `PENDIENTE_PAGO`, `CONFIRMADA`, `EN_CURSO`, `COMPLETADA`, `CANCELADA` |
| `ModalidadTarifa` | `HORA`, `DIA`, `MES` |
| `TipoVehiculo` | `SEDAN`, `SUV`, `CAMIONETA`, `MOTO`, `ELECTRICO`, `OTRO` |
| `EstadoEspacio` | `DISPONIBLE`, `OCUPADO`, `RESERVADO`, `MANTENIMIENTO` (según backend) |
| `TipoEspacio` | `AUTO`, `MOTO`, `ELECTRICO`, `DISCAPACITADO` (según backend) |
| Rol | `DRIVER`, `HOST`, `PARKING_ADMIN`, `PARKING_OPERATOR`, `GENERAL_ADMIN`, `SUPER_ADMIN` |

> Si un enum del backend no está en este listado, se agrega al documento **antes** de crear el enum en Dart.

### 7.4 Errores

| HTTP | Significado | Acción en la app |
|---|---|---|
| 400 | Validación / regla de negocio | Mostrar `message` del backend |
| 401 | Token inválido o expirado | Limpiar sesión y volver a login |
| 403 | Sin permiso / ownership | Mostrar "No tenés permiso" y volver |
| 404 | Recurso inexistente | Mostrar estado vacío |
| 409 | Colisión / duplicado | Mostrar mensaje específico |
| 429 | Throttle (OTP resend) | Mostrar tiempo de espera |
| 500 | Error del servidor | Mostrar reintento |

**Formato estable esperado (`API-P-06`):**

```json
{
  "statusCode": 409,
  "code": "ESPACIO_NO_DISPONIBLE",
  "message": "El espacio ya está reservado en ese horario"
}
```

### 7.5 Fechas y zona horaria

- La API envía y recibe **ISO 8601** (`2026-10-28T14:00:00.000Z`).
- La app muestra en `America/La_Paz`.
- Toda conversión vive en `core/utils/date_formatter.dart`.
- Prohibido usar `DateTime.now()` para calcular precios o disponibilidad: lo hace la API.

### 7.6 IDs, paginación y archivos

- Todos los IDs son **UUID v4**.
- La app no asume paginación: hoy la mayoría de endpoints devuelve listas completas.
- Cuando exista (`API-P-02`), la app usará `page`/`limit` y `meta`.
- Subidas de archivos: `multipart/form-data` (registro HOST/PARKING_ADMIN, fotos, croquis).
- Tamaños y tipos se validan en la app **y** en la API.

---

## 8. Bloqueos y decisiones pendientes

| ID | Bloqueo | Impacto mobile | Responsable | Estado |
|---|---|---|---|---|
| API-P0-09 | `GET /estacionamientos/catalogo` exige JWT | M2 y modo invitado no funcionan | API | [ ] |
| API-P0-01 | Login no rechaza `isVerified=false` | Sesiones inválidas | API | [ ] |
| API-P0-02 | OTP no pasa `PENDING_APPROVAL → ACTIVE` | HOST/PARKING_ADMIN no operan | API | [ ] |
| API-P0-07 | `GET /reservas/:id` sin `@Roles` | Fuga de tickets entre conductores | API | [ ] |
| API-GAP-01 | No hay pagos | M5 bloqueada | API | [ ] |
| API-GAP-02 | Reservas nunca salen de `PENDIENTE_PAGO` | Historial y ticket incompletos | API | [ ] |
| API-GAP-03 | QR es texto plano | No se puede validar en garita | API | [ ] |
| API-GAP-04 | No hay check-in/out | Operador sin flujo real | API | [ ] |
| API-GAP-05 | Espacio no se bloquea por reserva | Disponibilidad irreal | API | [ ] |
| API-GAP-06 | No se liberan reservas vencidas | Espacios ocupados para siempre | API | [ ] |
| API-GAP-08 | No hay revisión documental | HOST/PARKING_ADMIN sin aprobación | API | [ ] |
| API-GAP-10 | No hay foto de perfil | Perfil limitado | API | [ ] |
| API-E10-02 | Reportes hardcodeados | Panel admin con datos falsos | API | [ ] |
| — | No existe recuperar contraseña | M1-10 queda informativa | API | [ ] |

### Decisiones que deben tomarse antes de M2/M4

1. **Visibilidad del catálogo:** confirmar que `GET /catalogo` será público (recomendado) o si el invitado debe registrarse.
2. **`espacios[]` en catálogo:** confirmar que es contrato estable y no un campo accidental.
3. **Envelope único:** decidir formato y aplicarlo en `API-P-01`.
4. **Rol de `/reports/general`:** `SUPER_ADMIN` vs `GENERAL_ADMIN` (`API-P0-10`).
5. **`GET /reservas/:id`:** confirmar regla de ownership (driver dueño, operador del tenant, admin).

---

## 9. Pruebas y calidad

### 9.1 Pruebas mínimas por fase

| Fase | Prueba |
|---|---|
| M0 | Login de prueba, persistencia de token, 401 limpia sesión |
| M1 | Login de los 6 roles; registro DRIVER completo; OTP inválido/expirado; logout |
| M2 | Catálogo con datos, catálogo vacío, API caída; detalle con tarifas/servicios |
| M3 | CRUD vehículo; placa duplicada 409; predeterminado único |
| M4 | Cotizar/crear/leer/cancelar; colisión 409; fechas 400; ajeno 403 |
| M6 | Reseña de reserva completada; doble reseña rechazada |
| M7 | Matriz de permisos por rol; 403 visible |
| M8 | Flujo crítico E2E + build release |

### 9.2 Comandos

```bash
cd /home/diego/dev/parkingo_app
flutter pub get
flutter analyze
flutter test
flutter run --dart-define=API_BASE_URL=http://<IP-LAN>:3000/api
```

### 9.3 Regla de revisión

- Un PR de integración **no se aprueba** si agrega datos mock en una ruta de producción.
- Un PR **no se aprueba** si rompe la estructura `data/domain/presentation`.
- Un PR **no se aprueba** si duplica un DTO que ya existe en otro módulo.

---

## 10. Definición de Terminado global (Mobile)

La app se considera **terminada** cuando se cumplen TODOS:

- [ ] No queda ningún mock en rutas de producción (`MockCredentials`, `_parqueos`, vehículos falsos, reservas falsas).
- [ ] Login, registro DRIVER, OTP y logout funcionan contra la API para los 6 roles.
- [ ] Catálogo, detalle, tarifas, servicios y croquis vienen de la BD.
- [ ] CRUD de vehículos 100 % persistido.
- [ ] Reservas: cotizar → crear → ver → cancelar contra la API, con errores reales.
- [ ] Calificaciones solo sobre reservas `COMPLETADA`.
- [ ] Paneles de propietario, operador y admin sin placeholders.
- [ ] `flutter analyze` sin errores.
- [ ] `flutter test` en verde.
- [ ] Build release instalable en Android.
- [ ] Este documento actualizado y acta firmada.

**Fecha de cumplimiento:** ____

---

## 11. Acta de cierre

| Campo | Valor |
|---|---|
| Fecha de inicio del plan | 2026-11-06 |
| Fecha de cierre de la app | ____ |
| Cerrado por | ____ |
| Commit/tag de cierre | ____ |
| Versión publicada | ____ |
| Observaciones | ____ |

---

## Anexo A — Orden de ejecución resumido

```
1. API: cerrar API-P0-01, API-P0-02, API-P0-07, API-P0-09
2. App: M0  (red, sesión, errores, guards)
3. App: M1  (auth real + OTP + roles)
4. App: M2  (catálogo + invitado + detalle)
5. App: M3  (vehículos)
6. App: M4  (reservas)
7. App: M6  (calificaciones)
8. App: M7  (propietario, operador, admin)
9. API: E4 + E5 (pagos, QR, garita)  →  App: M5
10. App: M8 (hardening + release)
```

## Anexo B — Configuración local

```bash
# 1. Backend
cd /home/diego/dev/parkingo_web/parkingo-api
npm run start:dev
# Debe escuchar en 0.0.0.0:3000

# 2. IP de la máquina
hostname -I | awk '{print $1}'

# 3. App apuntando a la API
cd /home/diego/dev/parkingo_app
flutter run --dart-define=API_BASE_URL=http://<IP-LAN>:3000/api
```

- Credenciales seed: `admin@parkingo.com` / `password123`.
- El código OTP se imprime en la consola del backend.
- Swagger: `http://<IP-LAN>:3000/api/docs`.

## Anexo C — Documentos relacionados

| Documento | Contenido |
|---|---|
| `api.md` | Fases E1–E7, 51 endpoints, P0, gaps y DoD del backend |
| `web.md` | Rutas, mocks, contratos y tareas de la web |
| `README.md` | Índice y convención de IDs |
