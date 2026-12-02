# PARKINGO · Plan de Frontend Web

> Documento de seguimiento del frontend web `parking-go-front` (React 19 + Vite).
> Cada tarea tiene checkbox, estado y campos de fecha para saber **cuándo empieza y cuándo termina**.

| Campo | Valor |
|---|---|
| Fecha de creación | 2026-11-06 |
| Última actualización | 2026-11-06 |
| Responsable | _(completar)_ |
| Estado global | 🟡 En progreso |
| Fecha objetivo de cierre | _(completar)_ |
| **Fecha real de cierre** | _(completar al terminar TODO)_ |
| Repositorio | `/home/diego/dev/parkingo_web/parking-go-front` |
| Stack | React 19 · Vite 8 · TypeScript 6 · React Router 8 · Zustand · TanStack Query · Axios · Tailwind 4 · Konva · Leaflet · Chart.js · Playwright |
| Backend | `http://localhost:3000/api` (plan en `api.md`) |

> **Nota de alcance:** este documento cubre **solo la web React** (`parking-go-front`). La app Flutter (`/home/diego/dev/parkingo_app`) es otro cliente y se planifica aparte.

## Cómo usar este documento

1. Una tarea empieza cuando se le pone **Fecha inicio**; termina cuando se marca `[x]` y se pone **Fecha fin**.
2. No se cierra una pantalla sin cumplir su **Definición de Terminado (DoD)**.
3. Los IDs son estables: `WEB-P0-xx`, `WEB-Pantalla-xx`.
4. Al final está el **Acta de cierre**.

### Leyenda

| Símbolo | Significado |
|---|---|
| 🟢 | Listo / conectado a API real |
| 🟡 | Funciona parcialmente o con fallback |
| 🔴 | Roto, simulado o dependiente de endpoint inexistente |
| ⚫ | No existe |
| `[ ]` | Pendiente |
| `[~]` | En progreso |
| `[x]` | Terminado |

---

## 0. Estado global en una línea

La web **se ve completa** y navega, pero una parte importante funciona con **mocks silenciosos**: catálogo de parqueos, vehículos, reserva activa, historial, reseñas y el landing. Si el backend falla, la UI **simula éxito**. Eso es el mayor riesgo de demo y lo primero a eliminar.

---

## 1. Estructura real del frontend

### 1.1 Módulos (`src/modules`)

| Módulo | Rol | Estado |
|---|---|---|
| `auth` | Login, registro, OTP, términos, perfil | 🟡 conectado, contrato frágil |
| `landing` | Página pública | 🔴 datos mock |
| `driver` | Panel del conductor | 🟡 conectado + mocks |
| `parking-admin` | Administrador de un parqueo | 🟢 conectado |
| `host` | Anfitrión | 🟡 solo layout/sidebar |
| `parking-operator` | Operador de garita | 🔴 solo perfil |
| `general-admin` | Admin general | 🟡 conectado |
| `admin` | Admin (duplicado de general-admin) | 🟡 conectado |
| `estacionamientos` | Configuración del parqueo (niveles, espacios, tarifas, servicios, croquis, operadores, horarios) | 🟢 conectado |
| `tenants` | Gestión de tenants | 🟢 conectado |
| `calificaciones` | Reseñas | 🟡 infra lista, UI parcial |
| `settings` | Ajustes | 🟡 |

### 1.2 Rutas (`src/router.tsx`)

| Ruta | Pantalla |
|---|---|
| `/` | LandingPage |
| `/about` | _(por definir)_ |
| `/auth` | AuthPage (login/registro/OTP) |
| `/dashboard/driver` | DriverDashboardPage |
| `/dashboard/parking-admin` | Panel PARKING_ADMIN |
| `/dashboard/parking-admin/users` | ParkingAdminUsersPage |
| `/dashboard/parking-admin/tenants` | TenantsManagementPage |
| `/dashboard/parking-admin/estacionamiento` | TenantEstacionamientoPage |
| `/dashboard/parking-admin/profile` | ParkingAdminProfilePage |
| `/dashboard/operator` | Panel operador |
| `/dashboard/operator/profile` | ParkingOperatorProfilePage |
| `/dashboard/general-admin` | Panel GENERAL_ADMIN |
| `/dashboard/general-admin/reports` | GeneralReportsPage |
| `/dashboard/general-admin/users` | UsersManagementPage |
| `/dashboard/general-admin/roles-permissions` | RolesPermissionsPage |
| `/dashboard/general-admin/tenants` | TenantsManagementPage |
| `/dashboard/general-admin/solicitudes` | AdminSolicitudesEstacionamientosPage |
| `/dashboard/general-admin/estacionamientos` | AdminSolicitudesEstacionamientosPage |
| `/dashboard/general-admin/profile` | AdminProfilePage |
| `/dashboard/admin/*` | Duplica las rutas de general-admin |
| `/dashboard/driver/*` | Vistas internas por `activeView` |

> ⚠️ `dashboard/admin` y `dashboard/general-admin` apuntan a las mismas páginas. Decidir si se unifican o si `admin` desaparece.

### 1.3 Vistas internas del conductor

`DriverDashboardPage` maneja `activeView`:

- [x] `mapa-busqueda` — Buscar parqueos
- [x] `ticket-activo` — Ticket / reserva activa
- [x] `mis-vehiculos` — Mis vehículos
- [x] `mis-reservas` — Historial
- [x] `calificar` — Reseñas
- [x] `mi-perfil` — Perfil

Al no usar subrutas, **no se puede enlazar ni recargar** una vista concreta. Evaluar pasar a rutas hijas (`/dashboard/driver/vehiculos`, etc.).

---

## 2. Inventario de llamadas HTTP reales

Base URL: `src/core/api/parkingoApi.ts:5` → `http://localhost:3000/api` **(hardcodeada)**.
Token: `localStorage['parkingo_token']` → header `Authorization: Bearer`.

### 2.1 Auth y perfil — `src/modules/auth/infrastructure`
| Método | Ruta | Archivo |
|---|---|---|
| POST | `/auth/login` | `HttpAuthRepository.ts:12` |
| POST | `/auth/register` (multipart) | `HttpAuthRepository.ts:50,60` |
| POST | `/auth/verify-otp` | `HttpAuthRepository.ts:79` |
| POST | `/auth/resend-otp` | `HttpAuthRepository.ts:100` |
| GET | `/configuracion/terminos-condiciones` | `HttpTermsRepository.ts:51` |
| PATCH | `/usuarios/:userId` | `HttpUserProfileRepository.ts:7` |

### 2.2 Driver — `src/modules/driver/infrastructure/HttpDriverRepository.ts`
| Método | Ruta | Línea |
|---|---|---|
| GET | `/estacionamientos/catalogo` | 173 |
| GET | `/vehiculos/mis-vehiculos` | 185 |
| POST | `/vehiculos` | 220 |
| PATCH | `/vehiculos/:id/predeterminado` | 259 |
| DELETE | `/vehiculos/:id` | 289 |
| GET | `/reservas/mis-reservas` | 340 |
| POST | `/reservas/cotizar` | 351 |
| POST | `/reservas` | 356 |
| PATCH | `/reservas/:id/cancelar` | 361 |
| GET | `/estacionamientos/catalogo` (autoselección de espacio) | 408 |
| PATCH | `/usuarios/:userId` | 530 |

> La ruta `GET /reservas/:id` existe en el backend pero **la web no la usa**.
> `getReviews` / `createReview` **no llaman a la API**, aunque `HttpCalificacionRepository` ya existe.

### 2.3 Admin / General Admin — `src/modules/admin/infrastructure/HttpAdminRepository.ts`
| Método | Ruta | Línea |
|---|---|---|
| GET | `/reports/general` | 9 |
| GET | `/usuarios` | 14 |
| PATCH | `/usuarios/:id` | 30, 42 |
| POST | `/usuarios` | 37 |
| GET | `/roles` | 47 |
| GET | `/permissions` | 52 |
| PATCH | `/roles/:roleId` | 63 |

### 2.4 Parking Admin — `src/modules/parking-admin/infrastructure/HttpParkingAdminRepository.ts`
| Método | Ruta | Línea |
|---|---|---|
| GET | `/roles` | 30 |
| GET | `/usuarios` | 86 |
| POST | `/usuarios` | 115 |
| PATCH | `/usuarios/:id` | 139, 149 |
| GET | `/usuarios/:id` | 145, 166 |
| DELETE | `/usuarios/:id` | 156 |

### 2.5 Estacionamientos — `src/modules/estacionamientos/infrastructure`
| Método | Ruta | Archivo |
|---|---|---|
| GET | `/estacionamientos/me` | `HttpEstacionamientoRepository.ts:15` |
| POST | `/estacionamientos` (multipart) | `:45` |
| GET | `/admin/estacionamientos?estado=` | `:54` |
| PATCH | `/admin/estacionamientos/:id/aprobar` | `:61` |
| PATCH | `/admin/estacionamientos/:id/rechazar` | `:68` |
| PATCH | `/admin/estacionamientos/:id/inhabilitar` | `:76` |
| PUT | `/estacionamientos/me/horarios` | `:83` |
| POST | `/estacionamientos/me/fotos` | `:94` |
| DELETE | `/estacionamientos/me/fotos/:fotoId` | `:107` |
| GET/POST/DELETE | `/estacionamientos/me/niveles` | `HttpNivelRepository.ts` |
| GET/POST/PATCH/DELETE | `/estacionamientos/me/espacios` | `HttpEspacioRepository.ts` |
| GET/POST/PATCH/DELETE | `/estacionamientos/me/tarifas` | `HttpTarifaRepository.ts` |
| GET/POST/PATCH/DELETE | `/estacionamientos/me/servicios` | `HttpServicioExtraRepository.ts` |
| GET/PUT | `/estacionamientos/me/niveles/:nivelId/croquis` | `HttpCroquisRepository.ts:7,27` |
| GET | `/estacionamientos/:estacionamientoId/niveles/:nivelId/croquis` | `HttpCroquisRepository.ts:17` |
| POST | `/estacionamientos/me/niveles/:nivelId/croquis/fondo-imagen` | `HttpCroquisRepository.ts:37` |
| GET | `/estacionamientos/:id/operadores` | `HttpEstacionamientoOperadorRepository.ts:14` |
| GET | `/estacionamientos/:id/operadores-disponibles` | `:23` |
| POST | `/estacionamientos/:id/operadores` | `:33` |
| DELETE | `/estacionamientos/:id/operadores/:usuarioId` | `:44` |

### 2.6 Tenants — `src/modules/tenants/infrastructure/HttpTenantRepository.ts`
`GET/POST/PATCH/DELETE /tenants`, `PATCH /tenants/:id/baja`, `GET/PUT /tenants/:tenantId/horarios`.

### 2.7 Calificaciones — `src/modules/calificaciones/infrastructure/HttpCalificacionRepository.ts`
| Método | Ruta |
|---|---|
| POST | `/calificaciones` |
| GET | `/calificaciones/tenant` |
| GET | `/calificaciones/estacionamiento/:id` |
| GET | `/calificaciones/mis-resenas` |

### 2.8 Landing — `src/modules/landing/infrastructure/repositories/MockParkingRepository.ts`
**No llama a la API.** Usa `src/modules/landing/data/parkingSpotsData.ts`.

---

## 3. Mocks y simulaciones peligrosas (P0 frontend)

| ID | Problema | Archivo | Impacto |
|---|---|---|---|
| WEB-P0-01 | `parkingsState` estático: si el catálogo falla o viene vacío, muestra parqueos inventados | `HttpDriverRepository.ts:178-180` | El conductor reserva sobre datos que no existen |
| WEB-P0-02 | `vehiclesState` estático como fallback | `HttpDriverRepository.ts:206-211` | Muestra vehículos que el usuario no registró |
| WEB-P0-03 | `activeBookingState` y `bookingsHistoryState` estáticos | `HttpDriverRepository.ts:377-395` | Ticket e historial falsos |
| WEB-P0-04 | `reviewsState` estático y `createReview` **nunca llama a la API** | `HttpDriverRepository.ts:150,494-513` | Reseñas que no se persisten |
| WEB-P0-05 | `createBooking` cae a una reserva fabricada si falla o falta `espacioId` | `HttpDriverRepository.ts:421-489` | **Simula reserva exitosa** sin tocar el backend |
| WEB-P0-06 | `cancelBooking` ignora el error de la API y marca cancelado localmente | `HttpDriverRepository.ts:491-515` | El usuario cree que canceló y el espacio sigue ocupado |
| WEB-P0-07 | Autoselección de espacio lee `niveles[].espacios` del catálogo, campo que el backend no garantiza | `HttpDriverRepository.ts:408-425` | Nunca encuentra espacio → siempre cae al mock |
| WEB-P0-08 | Landing con parqueos hardcodeados | `MockParkingRepository.ts`, `parkingSpotsData.ts` | Datos falsos en la página pública |
| WEB-P0-09 | `GET /reports/general` usado por GENERAL_ADMIN, pero el backend solo permite SUPER_ADMIN | `HttpAdminRepository.ts:9` | 403 → dashboard roto o con fallback |
| WEB-P0-10 | Perfil se actualiza con `PATCH /usuarios/:id` sin restringir campos | `HttpUserProfileRepository.ts:7` | Depende de un endpoint con P0 de seguridad |

**Regla:** ningún repositorio del frontend debe devolver datos inventados. Si la API falla: estado de error visible + reintento. Los mocks solo permitidos detrás de un flag `VITE_USE_MOCKS=true` para desarrollo.

---

## 4. Discrepancias de contrato Frontend ↔ Backend

| ID | Discrepancia | Evidencia | Acción |
|---|---|---|---|
| WEB-C-01 | Base URL hardcodeada | `parkingoApi.ts:5` | Usar `import.meta.env.VITE_API_URL` con fallback |
| WEB-C-02 | Tres envelopes distintos: `{success,message,data}`, `{data}`, respuesta cruda | auth/reports vs admin vs reservas | Unificar con el backend y tipar un `ApiResponse<T>` único |
| WEB-C-03 | `HttpAdminRepository` espera `{ data: {...} }` en `/usuarios`, `/roles` | `HttpAdminRepository.ts:14,47,52` | Ajustar cuando el backend unifique envelope |
| WEB-C-04 | `HttpTermsRepository` tolera `TermItem[]` o `{data:TermItem[]}` | `HttpTermsRepository.ts:51` | Tipar el contrato real |
| WEB-C-05 | El catálogo no garantiza `niveles[].espacios` | `HttpDriverRepository.ts:414` | Añadir endpoint de disponibilidad o incluirlo en el catálogo |
| WEB-C-06 | `/reports/general` restringido a SUPER_ADMIN | `reports.controller.ts:21` | Decidir rol y alinear ambos lados |
| WEB-C-07 | `GET /reservas/:id` no se usa | — | Usar para el detalle del ticket en vez de filtrar el historial |
| WEB-C-08 | `HttpCalificacionRepository` existe pero el driver usa `reviewsState` | `HttpDriverRepository.ts:494` | Cablear la UI a la API real |
| WEB-C-09 | Fechas: el backend devuelve ISO; la UI muestra `toLocaleString()` sin timezone | `HttpDriverRepository.ts:328` | Centralizar formateo en `America/La_Paz` |
| WEB-C-10 | Enums de estado mapeados a mano (`PENDIENTE_PAGO → ACTIVE`) | `HttpDriverRepository.ts:334-340` | Tipar el enum compartido y mapear explícito |

---

## 5. Tareas por pantalla

### 5.1 Landing pública

- [ ] **WEB-L-01** Reemplazar `MockParkingRepository` por datos reales o marcar la sección como "demo"
- [ ] **WEB-L-02** Conectar "parqueos destacados" a `GET /api/estacionamientos/catalogo`
- [ ] **WEB-L-03** Botones de rol → `/auth?mode=register&role=...`
- [ ] **WEB-L-04** Revisar responsive y accesibilidad
- [ ] **WEB-L-05** Quitar datos de prueba de `parkingSpotsData.ts`

**DoD:** ningún dato inventado visible en producción.

| Fecha inicio | Fecha fin |
|---|---|
| | |

### 5.2 Auth

- [ ] **WEB-A-01** Login real y guardado de token
- [ ] **WEB-A-02** Registro DRIVER
- [ ] **WEB-A-03** Registro HOST/PARKING_ADMIN con PDF
- [ ] **WEB-A-04** Flujo OTP (verificar y reenviar)
- [ ] **WEB-A-05** Aceptación de términos
- [ ] **WEB-A-06** Manejo de 401 sin loop de redirección
- [ ] **WEB-A-07** Mensajes de error del backend visibles (no genéricos)
- [ ] **WEB-A-08** Recuperar contraseña (cuando el backend exista)

**DoD:** login + registro + OTP de los 6 roles sin mocks.

| Fecha inicio | Fecha fin |
|---|---|
| | |

### 5.3 Driver — Buscar parqueos

- [ ] **WEB-D-01** Catálogo real con loading/empty/error
- [ ] **WEB-D-02** Eliminar `parkingsState` y su fallback
- [ ] **WEB-D-03** Filtros por categoría y búsqueda
- [ ] **WEB-D-04** Mapa Leaflet con coordenadas reales
- [ ] **WEB-D-05** Detalle con tarifas y servicios reales (`/estacionamientos/:id/tarifas`, `/servicios`)
- [ ] **WEB-D-06** Croquis real por nivel
- [ ] **WEB-D-07** Selección de espacio válida (endpoint o campo garantizado)

**DoD:** el conductor ve exactamente lo que hay en la BD.

| Fecha inicio | Fecha fin |
|---|---|
| | |

### 5.4 Driver — Reserva

- [ ] **WEB-D-10** Cotización real (`POST /reservas/cotizar`)
- [ ] **WEB-D-11** Creación real (`POST /reservas`) sin fallback fabricado
- [ ] **WEB-D-12** Mostrar errores reales: 409 colisión, 400 fechas, 403 ownership
- [ ] **WEB-D-13** Ticket con QR real (cuando exista QR firmado)
- [ ] **WEB-D-14** Cancelación real con confirmación y manejo de error
- [ ] **WEB-D-15** Estados completos: `PENDIENTE_PAGO`, `CONFIRMADA`, `EN_CURSO`, `COMPLETADA`, `CANCELADA`
- [ ] **WEB-D-16** Pantalla de pago (cuando exista módulo de pagos)

**DoD:** crear y cancelar una reserva afecta realmente la BD.

| Fecha inicio | Fecha fin |
|---|---|
| | |

### 5.5 Driver — Vehículos

- [ ] **WEB-D-20** Listar desde `/vehiculos/mis-vehiculos` sin fallback
- [ ] **WEB-D-21** Crear vehículo con tipo/placa/modelo/color
- [ ] **WEB-D-22** Marcar predeterminado
- [ ] **WEB-D-23** Eliminar con confirmación
- [ ] **WEB-D-24** Validación de placa alineada al backend

**DoD:** CRUD de vehículos 100 % persistido.

| Fecha inicio | Fecha fin |
|---|---|
| | |

### 5.6 Driver — Historial y reseñas

- [ ] **WEB-D-30** Historial desde `/reservas/mis-reservas` sin `bookingsHistoryState`
- [ ] **WEB-D-31** Detalle desde `/reservas/:id`
- [ ] **WEB-D-32** Cablear reseñas a `HttpCalificacionRepository`
- [ ] **WEB-D-33** Solo permitir calificar reservas `COMPLETADA`
- [ ] **WEB-D-34** Eliminar `reviewsState`

**DoD:** historial y reseñas derivados de la API.

| Fecha inicio | Fecha fin |
|---|---|
| | |

### 5.7 Driver — Perfil

- [ ] **WEB-D-40** Cargar perfil desde el login o `GET /usuarios/:id`
- [ ] **WEB-D-41** Editar solo campos permitidos (no `roleId`/`status`)
- [ ] **WEB-D-42** Foto de perfil (cuando el backend lo soporte)
- [ ] **WEB-D-43** Cerrar sesión limpia (token + estado)

**DoD:** perfil real y sin escalada de privilegios.

| Fecha inicio | Fecha fin |
|---|---|
| | |

### 5.8 Parking Admin

- [ ] **WEB-PA-01** Dashboard del parqueo
- [ ] **WEB-PA-02** Gestión de operadores
- [ ] **WEB-PA-03** Gestión de usuarios del parqueo
- [ ] **WEB-PA-04** Configuración: niveles, espacios, tarifas, servicios, croquis, horarios
- [ ] **WEB-PA-05** Subida de fotos del parqueo
- [ ] **WEB-PA-06** Ver reservas del estacionamiento (`GET /reservas/estacionamiento/:id`)
- [ ] **WEB-PA-07** Ver reseñas del tenant
- [ ] **WEB-PA-08** Ocultar acciones no permitidas por su rol

**DoD:** PARKING_ADMIN administra su parqueo sin tocar endpoints ajenos.

| Fecha inicio | Fecha fin |
|---|---|
| | |

### 5.9 General Admin

- [ ] **WEB-GA-01** Reportes reales (`/reports/general`)
- [ ] **WEB-GA-02** Usuarios: crear/editar/desactivar
- [ ] **WEB-GA-03** Roles y permisos
- [ ] **WEB-GA-04** Tenants
- [ ] **WEB-GA-05** Solicitudes de estacionamientos (aprobar/rechazar/inhabilitar)
- [ ] **WEB-GA-06** Exportar reportes (cuando exista)
- [ ] **WEB-GA-07** Unificar `dashboard/admin` y `dashboard/general-admin`

**DoD:** panel de administración con datos reales y sin duplicidad de rutas.

| Fecha inicio | Fecha fin |
|---|---|
| | |

### 5.10 Parking Operator

- [ ] **WEB-O-01** Pantalla de garita (check-in/check-out) — **bloqueada por backend**
- [ ] **WEB-O-02** Escaneo/validación de QR — **bloqueada por backend**
- [ ] **WEB-O-03** Perfil del operador
- [ ] **WEB-O-04** Ocultar módulo si el rol no está implementado en backend

**DoD:** operador puede operar o el módulo no se muestra.

| Fecha inicio | Fecha fin |
|---|---|
| | |

### 5.11 Host

- [ ] **WEB-H-01** Verificar si `host` debe tener panel propio o reutiliza `parking-admin`
- [ ] **WEB-H-02** Layout y sidebar funcionales
- [ ] **WEB-H-03** Rutas registradas en el router

**DoD:** el rol HOST tiene un destino claro al loguearse.

| Fecha inicio | Fecha fin |
|---|---|
| | |

---

## 6. Método de pruebas del frontend

**Stack:** Playwright (ya configurado: `playwright.config.ts`, `e2e/smoke.spec.ts`).

### 6.1 Estructura propuesta

```
e2e/
├── fixtures/
│   └── auth.fixture.ts       # login programático por rol
├── smoke.spec.ts             # ya existe
├── auth.spec.ts
├── driver-catalogo.spec.ts
├── driver-reserva.spec.ts
├── driver-vehiculos.spec.ts
├── parking-admin.spec.ts
└── general-admin.spec.ts
```

### 6.2 Reglas

1. **Sin mocks en e2e:** correr contra el backend real con BD sembrada (`parkingo_test`).
2. **`auth.fixture.ts`** hace login por API y siembra `localStorage['parkingo_token']` antes de navegar.
3. **Prohibido** que un test pase con datos inventados: si el catálogo viene vacío, el test debe fallar con empty state visible.
4. **Casos obligatorios:**
   - login inválido muestra error del backend
   - catálogo real lista ≥1 parqueo sembrado
   - crear reserva aparece en historial
   - cancelar reserva cambia el estado en la UI **y** en la API
   - crear vehículo aparece tras recargar
   - GENERAL_ADMIN entra a reportes sin 403
5. **Contrato:** test de humo que recorra las rutas principales y falle ante error 500/403 inesperado.
6. **CI:** `npm run build` + `npm run lint` + `npm run test:e2e`.

### 6.3 Tareas

- [ ] **WEB-T-01** `e2e/fixtures/auth.fixture.ts`
- [ ] **WEB-T-02** `e2e/auth.spec.ts`
- [ ] **WEB-T-03** `e2e/driver-catalogo.spec.ts`
- [ ] **WEB-T-04** `e2e/driver-reserva.spec.ts`
- [ ] **WEB-T-05** `e2e/driver-vehiculos.spec.ts`
- [ ] **WEB-T-06** `e2e/parking-admin.spec.ts`
- [ ] **WEB-T-07** `e2e/general-admin.spec.ts`
- [ ] **WEB-T-08** `npm run build` en verde
- [ ] **WEB-T-09** `npm run lint` en verde
- [ ] **WEB-T-10** `npm run test:e2e` en verde

**DoD:** suite e2e contra backend real, sin mocks, en verde.

| Fecha inicio | Fecha fin |
|---|---|
| | |

---

## 7. Pulido de diseño

- [ ] **WEB-P-01** Variables de entorno: `VITE_API_URL`, `VITE_USE_MOCKS`
- [ ] **WEB-P-02** Cliente HTTP tipado con `ApiResponse<T>` único
- [ ] **WEB-P-03** Capa de dominio por módulo consistente (Domain / Infra / App / Presentation)
- [ ] **WEB-P-04** Eliminar `any` y `as` inseguros
- [ ] **WEB-P-05** Estados `loading` / `empty` / `error` en todas las pantallas
- [ ] **WEB-P-06** Componente de error con reintento (sin fallback silencioso)
- [ ] **WEB-P-07** Toasts de error reales (no "éxito" simulado)
- [ ] **WEB-P-08** Formateo centralizado de fechas y moneda (`America/La_Paz`, `Bs.`)
- [ ] **WEB-P-09** Accesibilidad: focus, aria-labels, contraste
- [ ] **WEB-P-10** Responsive en todas las rutas
- [ ] **WEB-P-11** Code splitting por ruta (`React.lazy`)
- [ ] **WEB-P-12** Unificar layouts/sidebars duplicados (`admin` vs `general-admin`, `host` vs `parking-admin`)
- [ ] **WEB-P-13** Guard de rutas por rol en el router (hoy se navega y el backend responde 403)
- [ ] **WEB-P-14** Documentar en README cómo levantar front + back

**Fecha inicio:** ____ · **Fecha fin:** ____

---

## 8. Roadmap por etapas (alineado con el backend)

| Etapa | Contenido | Depende de | Estado | Inicio | Fin |
|---|---|---|---|---|---|
| W1 — Quitar mocks | WEB-P0-01..10, flag `VITE_USE_MOCKS`, estados de error | API E1 | [ ] | | |
| W2 — Auth y RBAC | Login, registro, OTP, guards de ruta | API E1/E2 | [ ] | | |
| W3 — Driver catálogo | Catálogo, detalle, tarifas, servicios, croquis | API E6 | [ ] | | |
| W4 — Driver reservas | Cotizar, crear, ticket, cancelar, historial | API E8 | [ ] | | |
| W5 — Vehículos y perfil | CRUD vehículos, perfil real | API E7/E2 | [ ] | | |
| W6 — Paneles admin | Parking admin, general admin, reportes reales | API E10 | [ ] | | |
| W7 — Operador/garita | Check-in/out y QR | API GAP-03/04 | [ ] | | |
| W8 — Pulido | Envelopes, e2e, accesibilidad, performance | W1..W7 | [ ] | | |

**Regla de oro:** no empezar W4 sin W1 y W3. Si los mocks siguen activos, las pruebas de reserva pasan sin tocar el backend.

---

## 9. Definición de Terminado global (Web)

La web se considera **terminada** cuando se cumplen TODOS:

- [ ] No queda ningún dato mock visible en producción (catálogo, vehículos, reservas, historial, reseñas, landing).
- [ ] `createBooking`/`cancelBooking` fallan visiblemente si la API falla.
- [ ] Todo consumo HTTP usa `VITE_API_URL` y un envelope tipado único.
- [ ] Todos los flujos de los 6 roles funcionan contra el backend real.
- [ ] Guard de rutas por rol (no se navega a lo que el backend va a rechazar).
- [ ] `npm run build`, `npm run lint` y `npm run test:e2e` en verde.
- [ ] Estados loading/empty/error en todas las pantallas.
- [ ] Fechas en `America/La_Paz` y moneda `Bs.`.
- [ ] README actualizado.

**Fecha de cumplimiento:** ____

---

## 10. Acta de cierre

| Campo | Valor |
|---|---|
| Fecha de inicio del plan | 2026-11-06 |
| Fecha de cierre del frontend | ____ |
| Cerrado por | ____ |
| Commit/tag de cierre | ____ |
| Observaciones | ____ |

---

## Anexo A — Comandos útiles

```bash
cd /home/diego/dev/parkingo_web/parking-go-front
npm install
npm run dev          # http://localhost:5173
npm run build
npm run lint
npm run test:e2e
npm run test:e2e:ui
```

## Anexo B — Variables de entorno recomendadas

```env
# .env.local
VITE_API_URL=http://localhost:3000/api
VITE_USE_MOCKS=false
```

## Anexo C — Riesgos conocidos

1. La base URL hardcodeada rompe cualquier despliegue.
2. Los fallbacks silenciosos hacen que la demo "funcione" con el backend caído.
3. El backend restringe `/reports/general` a SUPER_ADMIN: el panel GENERAL_ADMIN puede estar mostrando 403 o datos cacheados.
4. El catálogo no garantiza `niveles[].espacios`, así que la autoselección de espacio falla y dispara el mock de reserva.
5. El rol `PARKING_OPERATOR` existe en el router pero no tiene flujo de backend.
