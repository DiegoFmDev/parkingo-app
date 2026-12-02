# PARKINGO · Plan de Backend y API

> Documento de seguimiento del backend `parkingo-api`.
> Cada tarea tiene checkbox, estado y campos de fecha para saber **cuándo empieza y cuándo termina**.

| Campo | Valor |
|---|---|
| Fecha de creación | 2026-11-06 |
| Última actualización | 2026-11-06 |
| Responsable | _(completar)_ |
| Estado global | 🟡 En progreso |
| Fecha objetivo de cierre | _(completar)_ |
| **Fecha real de cierre** | _(completar al terminar TODO)_ |
| Repositorio | `/home/diego/dev/parkingo_web/parkingo-api` |
| Stack | NestJS 12 · Prisma 7 · PostgreSQL · JWT · Vitest |

## Cómo usar este documento

1. Una tarea empieza cuando se le pone **Fecha inicio**; termina cuando se marca `[x]` y se pone **Fecha fin**.
2. No se cierra una etapa sin cumplir su **Definición de Terminado (DoD)**.
3. Los IDs son estables: `API-P0-xx`, `API-Etapa-Fase`.
4. Al final del documento está el **Acta de cierre**: solo se firma cuando todo está `[x]`.

### Leyenda

| Símbolo | Significado |
|---|---|
| 🟢 | Listo / funcional |
| 🟡 | A medias / funciona parcialmente |
| 🔴 | Existe pero es falso, incompleto o roto |
| ⚫ | No existe |
| `[ ]` | Pendiente |
| `[~]` | En progreso |
| `[x]` | Terminado |

---

## 0. Estado global en una línea

El 60 % "de vidriera" está hecho (auth, tenants, estructura del parqueo, vehículos, reservas de lectura/creación), pero **el núcleo transaccional está cortado**: no hay pagos, no hay QR real, no hay check-in/out, las reservas nunca salen de `PENDIENTE_PAGO` y los espacios nunca se liberan solos. Se puede consumir como API para demo, **no para producción**.

---

## 1. Semáforo por módulo

| Módulo | Estado | Qué hay de verdad | Qué falta / qué es falso |
|---|---|---|---|
| Auth | 🟡 | Registro con Strategy (driver vs. documentado), bcrypt, OTP por email, JWT | Login no valida `isVerified`; OTP no pasa `PENDING_APPROVAL → ACTIVE`; sin refresh token; sin recuperar contraseña |
| Roles / Permissions | 🟡 | CRUD roles, asignación de permisos, seeds | `GET /permissions` público; `GET /roles` sin `@Roles`; permisos nunca se aplican en guards (solo nombre de rol) |
| Usuarios | 🟡 | CRUD, mapper, roles, estados | `@UseGuards` solo con `JwtAuthGuard`; cualquier JWT lista/edita/borra; autoescalada de `roleId`/`status` |
| Tenants | 🟢 | CRUD, baja lógica, horarios por tenant | `tenant-horarios` usa `user.role?.name` cuando `role` es string → bypass de admin roto |
| Configuración / Términos | 🟢 | GET público, CRUD admin | Envelope distinto al resto |
| Estacionamientos (registro) | 🟢 | Registro multipart con fotos, Strategy por rol (HOST vs PARKING_ADMIN), aprobar/rechazar/inhabilitar | `/catalogo` exige JWT por guard de clase; aprobación no notifica |
| Niveles / Espacios / Tarifas / Servicios / Croquis | 🟢 | CRUD completo, ownership por tenant, imagen de fondo, estructura por defecto | `Espacio.estado` solo cambia manualmente; no hay bloqueo por reserva |
| Operadores | 🟡 | Listar, disponibles, asignar, desasignar | IDOR: no valida tenant del operador; rol `PARKING_OPERATOR` sin flujo de login real |
| Vehículos | 🟢 | CRUD con ownership, placa única, predeterminado automático | Sin documento/tipo de placa por país; mensajes de duplicado |
| Reservas | 🔴 | Cotizar (Decorator), crear transaccional con colisiones `[inicio,fin)`, snapshots de tarifa, listar, ver, cancelar | Solo `PENDIENTE_PAGO` y `CANCELADA`; nunca `CONFIRMADA/EN_CURSO/COMPLETADA`; no toca `Espacio.estado`; QR texto plano; `GET /:id` sin `@Roles` |
| Pagos | ⚫ | Modelo `Pago` + enum `EstadoPago` en Prisma | Cero endpoints, cero acciones, cero integración |
| QR / Check-in / Check-out / Garita | ⚫ | `qrToken` generado como string | Sin validación, escaneo ni endpoints de operador |
| Calificaciones | 🟢 | Crear (DRIVER), por tenant, mis reseñas, resumen | No verifica reserva `COMPLETADA` antes de calificar |
| Reportes | 🔴 | Solo usuarios son reales | KPIs y gráficos hardcodeados; solo SUPER_ADMIN |
| Mailer | 🟢 | Envío OTP/registro | Sin plantillas HTML, cola ni reintentos |
| Seeders | 🟡 | roles, permisos, términos, superadmin | `index.ts` no ejecuta `superadmin.seeder.ts` → `npm run seed` deja BD sin admin |
| Tests | 🔴 | 6 tests del Decorator pasan | e2e espera `Hello World!`; `auth.controller.spec.ts` falla por DI |

---

## 2. Inventario de endpoints reales

Prefijo global: `/api` (`src/main.ts`). Todos los listados abajo lo incluyen.

### 2.1 Auth — `src/modules/auth`
- [x] `POST /api/auth/register` — público, multipart (PDF obligatorio para HOST/PARKING_ADMIN)
- [x] `POST /api/auth/login` — público
- [x] `POST /api/auth/verify-otp` — público
- [x] `POST /api/auth/resend-otp` — público, throttled

### 2.2 Configuración — `src/modules/configuracion`
- [x] `GET /api/configuracion/terminos-condiciones` — público
- [x] `POST /api/configuracion/terminos-condiciones` — SUPER_ADMIN, GENERAL_ADMIN
- [x] `PATCH /api/configuracion/terminos-condiciones/:id` — SUPER_ADMIN, GENERAL_ADMIN
- [x] `DELETE /api/configuracion/terminos-condiciones/:id` — SUPER_ADMIN, GENERAL_ADMIN

### 2.3 Roles / Permissions — `src/modules/roles`
- [x] `GET /api/roles` — autenticado (sin `@Roles`)
- [x] `POST /api/roles` — SUPER_ADMIN
- [x] `PATCH /api/roles/:id` — SUPER_ADMIN
- [x] `DELETE /api/roles/:id` — SUPER_ADMIN
- [x] `GET /api/permissions` — **público (bug)**

### 2.4 Usuarios — `src/modules/usuarios`
- [x] `GET /api/usuarios` — solo JWT (**bug**)
- [x] `GET /api/usuarios/:id` — solo JWT
- [x] `POST /api/usuarios` — solo JWT
- [x] `PATCH /api/usuarios/:id` — solo JWT
- [x] `DELETE /api/usuarios/:id` — solo JWT

### 2.5 Tenants — `src/modules/tenants`
- [x] `POST /api/tenants` — PARKING_ADMIN, HOST
- [x] `GET /api/tenants` — PARKING_ADMIN, HOST, GENERAL_ADMIN, SUPER_ADMIN
- [x] `GET /api/tenants/:id` — ídem
- [x] `PATCH /api/tenants/:id` — ídem
- [x] `PATCH /api/tenants/:id/baja` — ídem
- [x] `DELETE /api/tenants/:id` — GENERAL_ADMIN, SUPER_ADMIN
- [x] `GET /api/tenants/:tenantId/horarios` — 4 roles
- [x] `PUT /api/tenants/:tenantId/horarios` — 4 roles

### 2.6 Estacionamientos — `src/modules/estacionamientos`
- [x] `GET /api/estacionamientos/catalogo` — **exige JWT por guard de clase (bug)**
- [x] `POST /api/estacionamientos` — PARKING_ADMIN, HOST (multipart)
- [x] `GET /api/estacionamientos/me` — PARKING_ADMIN, HOST
- [x] `PUT /api/estacionamientos/me/horarios`
- [x] `POST /api/estacionamientos/me/fotos`
- [x] `DELETE /api/estacionamientos/me/fotos/:fotoId`
- [x] `GET /api/admin/estacionamientos` — GENERAL_ADMIN, SUPER_ADMIN
- [x] `PATCH /api/admin/estacionamientos/:id/aprobar`
- [x] `PATCH /api/admin/estacionamientos/:id/rechazar`
- [x] `PATCH /api/admin/estacionamientos/:id/inhabilitar`
- [x] `POST|GET /api/estacionamientos/me/niveles`
- [x] `DELETE /api/estacionamientos/me/niveles/:id`
- [x] `POST|GET /api/estacionamientos/me/espacios`
- [x] `PATCH|DELETE /api/estacionamientos/me/espacios/:id`
- [x] `POST|GET /api/estacionamientos/me/tarifas`
- [x] `PATCH|DELETE /api/estacionamientos/me/tarifas/:id`
- [x] `POST|GET /api/estacionamientos/me/servicios`
- [x] `PATCH|DELETE /api/estacionamientos/me/servicios/:id`
- [x] `GET /api/estacionamientos/:id/tarifas`
- [x] `GET /api/estacionamientos/:id/servicios`
- [x] `GET|PUT /api/estacionamientos/me/niveles/:nivelId/croquis`
- [x] `GET /api/estacionamientos/:estacionamientoId/niveles/:nivelId/croquis`
- [x] `POST /api/estacionamientos/me/niveles/:nivelId/croquis/fondo-imagen`
- [x] `GET /api/estacionamientos/:id/operadores`
- [x] `GET /api/estacionamientos/:id/operadores-disponibles`
- [x] `POST /api/estacionamientos/:id/operadores`
- [x] `DELETE /api/estacionamientos/:id/operadores/:usuarioId`

### 2.7 Vehículos — `src/modules/vehiculos`
- [x] `POST /api/vehiculos` — DRIVER
- [x] `GET /api/vehiculos/mis-vehiculos` — DRIVER
- [x] `PATCH /api/vehiculos/:id/predeterminado` — DRIVER
- [x] `DELETE /api/vehiculos/:id` — DRIVER

### 2.8 Reservas — `src/modules/reservas`
- [x] `POST /api/reservas/cotizar` — DRIVER, PARKING_OPERATOR
- [x] `POST /api/reservas` — DRIVER, PARKING_OPERATOR
- [x] `GET /api/reservas/mis-reservas` — DRIVER
- [x] `GET /api/reservas/estacionamiento/:id` — PARKING_ADMIN, HOST, PARKING_OPERATOR, SUPER_ADMIN
- [x] `GET /api/reservas/:id` — sin `@Roles` (**bug**)
- [x] `PATCH /api/reservas/:id/cancelar` — DRIVER

### 2.9 Calificaciones — `src/modules/calificaciones`
- [x] `POST /api/calificaciones` — DRIVER
- [x] `GET /api/calificaciones/mis-resenas` — DRIVER
- [x] `GET /api/calificaciones/tenant` — PARKING_ADMIN, HOST
- [x] `GET /api/calificaciones/estacionamiento/:estacionamientoId` — todos los roles

### 2.10 Reportes — `src/modules/reports`
- [x] `GET /api/reports/general` — SUPER_ADMIN

**Total: 51 endpoints.**

---

## 3. Orden canónico de consumo de la API

Este orden sirve para dos cosas: **construir el frontend** y **escribir la suite de integración**. Cada fase depende de la anterior.

### Fase 0 — Infraestructura

- [ ] **API-E0-01** Ejecutar `npx prisma generate`
- [ ] **API-E0-02** Ejecutar `npx prisma db push`
- [ ] **API-E0-03** Arreglar `prisma/seeders/index.ts` para ejecutar `superadmin.seeder.ts`
- [ ] **API-E0-04** Verificar `GET /api/configuracion/terminos-condiciones` → 200 sin token
- [ ] **API-E0-05** Documentar credenciales del superadmin inicial

**DoD:** base de datos con 17 tablas + 10 enums y un SUPER_ADMIN capaz de loguearse.

| Fecha inicio | Fecha fin |
|---|---|
| | |

### Fase 1 — Auth y onboarding

| # | Método | Ruta | Rol |
|---|---|---|---|
| 1 | POST | `/api/auth/register` | público (multipart) |
| 2 | POST | `/api/auth/verify-otp` | público |
| 3 | POST | `/api/auth/resend-otp` | público |
| 4 | POST | `/api/auth/login` | público |

- [ ] **API-E1-01** Registrar DRIVER sin archivo
- [ ] **API-E1-02** Registrar HOST/PARKING_ADMIN con PDF obligatorio (y rechazo sin PDF)
- [ ] **API-E1-03** Verificar OTP y comprobar `isVerified=true`
- [ ] **API-E1-04** Corregir transición `PENDING_APPROVAL → ACTIVE` en verify-otp
- [ ] **API-E1-05** Corregir login para rechazar `isVerified=false`
- [ ] **API-E1-06** Obtener token + rol para los 6 roles

**DoD:** login funcional de los 6 roles; ningún usuario sin verificar puede entrar.

| Fecha inicio | Fecha fin |
|---|---|
| | |

### Fase 2 — RBAC y usuarios (admin)

| # | Método | Ruta | Rol |
|---|---|---|---|
| 5 | GET | `/api/roles` | autenticado |
| 6 | GET | `/api/permissions` | autenticado (hoy público) |
| 7 | POST/PATCH/DELETE | `/api/roles`, `/api/roles/:id` | SUPER_ADMIN |
| 8 | GET | `/api/usuarios` | GENERAL_ADMIN / SUPER_ADMIN |
| 9 | POST | `/api/usuarios` | admin |
| 10 | GET/PATCH/DELETE | `/api/usuarios/:id` | admin o dueño con campos restringidos |

- [ ] **API-E2-01** Añadir `RolesGuard` + `@Roles` a `UsuariosController`
- [ ] **API-E2-02** Restringir `roleId`/`status` en `UpdateUsuarioAction`
- [ ] **API-E2-03** Proteger `GET /api/permissions`
- [ ] **API-E2-04** Añadir `@Roles` a `GET /api/roles`
- [ ] **API-E2-05** Matriz de permisos 200/403 por rol

**DoD:** matriz RBAC de 51 endpoints probada y en verde.

| Fecha inicio | Fecha fin |
|---|---|
| | |

### Fase 3 — Tenants

| # | Método | Ruta | Rol |
|---|---|---|---|
| 11 | POST | `/api/tenants` | PARKING_ADMIN, HOST |
| 12 | GET | `/api/tenants` | admin |
| 13 | GET/PATCH | `/api/tenants/:id` | owner o admin |
| 14 | PATCH | `/api/tenants/:id/baja` | owner o admin |
| 15 | DELETE | `/api/tenants/:id` | GENERAL_ADMIN, SUPER_ADMIN |
| 16 | GET/PUT | `/api/tenants/:tenantId/horarios` | owner o admin |

- [ ] **API-E3-01** Crear tenant desde PARKING_ADMIN y HOST
- [ ] **API-E3-02** Corregir `user.role?.name` → normalizar shape de identidad
- [ ] **API-E3-03** Probar GET/PUT de horarios con `DiaSemana`
- [ ] **API-E3-04** Probar baja lógica y borrado

**DoD:** tenant con horarios persistidos y ownership validado.

| Fecha inicio | Fecha fin |
|---|---|
| | |

### Fase 4 — Estructura del estacionamiento

- [ ] **API-E4-01** `POST /api/estacionamientos` (multipart, fotos)
- [ ] **API-E4-02** `GET /api/estacionamientos/me`
- [ ] **API-E4-03** `PUT /api/estacionamientos/me/horarios`
- [ ] **API-E4-04** `POST/DELETE /api/estacionamientos/me/fotos`
- [ ] **API-E4-05** Niveles: POST/GET/DELETE `me/niveles`
- [ ] **API-E4-06** Espacios: POST/GET/PATCH/DELETE `me/espacios`
- [ ] **API-E4-07** Tarifas: POST/GET/PATCH/DELETE `me/tarifas`
- [ ] **API-E4-08** Servicios: POST/GET/PATCH/DELETE `me/servicios`
- [ ] **API-E4-09** Croquis: GET/PUT + fondo-imagen
- [ ] **API-E4-10** Operadores: listar, disponibles, asignar, desasignar
- [ ] **API-E4-11** Corregir IDOR de operadores (validar tenant del operador)

**DoD:** un estacionamiento con ≥1 nivel, ≥2 espacios `DISPONIBLE`, 1 tarifa `HORA` y 1 servicio extra.

| Fecha inicio | Fecha fin |
|---|---|
| | |

### Fase 5 — Aprobación administrativa

- [ ] **API-E5-01** `GET /api/admin/estacionamientos`
- [ ] **API-E5-02** `PATCH :id/aprobar`
- [ ] **API-E5-03** `PATCH :id/rechazar`
- [ ] **API-E5-04** `PATCH :id/inhabilitar`
- [ ] **API-E5-05** Verificar que solo `APROBADO` aparece en catálogo

**DoD:** ciclo de aprobación completo y reflejado en catálogo.

| Fecha inicio | Fecha fin |
|---|---|
| | |

### Fase 6 — Catálogo (consumo público del driver)

- [ ] **API-E6-01** Hacer público `GET /api/estacionamientos/catalogo` (quitar guard de clase)
- [ ] **API-E6-02** Decidir y aplicar visibilidad de `:id/tarifas` y `:id/servicios`
- [ ] **API-E6-03** Croquis por nivel consultable por driver
- [ ] **API-E6-04** Paginación/filtros de catálogo (ciudad, precio, servicios)

**DoD:** un visitante sin token ve catálogo, tarifas, servicios y croquis.

| Fecha inicio | Fecha fin |
|---|---|
| | |

### Fase 7 — Vehículos (driver)

- [ ] **API-E7-01** `POST /api/vehiculos`
- [ ] **API-E7-02** `GET /api/vehiculos/mis-vehiculos`
- [ ] **API-E7-03** `PATCH :id/predeterminado` (uno solo por dueño)
- [ ] **API-E7-04** `DELETE :id` con ownership
- [ ] **API-E7-05** Placa duplicada → 409 con mensaje claro

**DoD:** CRUD de vehículos con ownership y predeterminado único.

| Fecha inicio | Fecha fin |
|---|---|
| | |

### Fase 8 — Reservas

- [ ] **API-E8-01** `POST /api/reservas/cotizar` (desglose base + servicios)
- [ ] **API-E8-02** `POST /api/reservas` (transacción + QR)
- [ ] **API-E8-03** `GET /api/reservas/mis-reservas`
- [ ] **API-E8-04** `GET /api/reservas/estacionamiento/:id`
- [ ] **API-E8-05** `GET /api/reservas/:id` + `@Roles`
- [ ] **API-E8-06** `PATCH /api/reservas/:id/cancelar`
- [ ] **API-E8-07** Colisión de intervalo `[inicio, fin)` → 409
- [ ] **API-E8-08** `inicio >= fin` → 400
- [ ] **API-E8-09** Espacio/servicio de otro tenant → 403/404
- [ ] **API-E8-10** Cancelación doble → 400/404 idempotente
- [ ] **API-E8-11** `GET /:id` con token de otro driver → 403

**DoD:** flujo cotizar → crear → leer → cancelar, con ownership y colisiones probadas.

| Fecha inicio | Fecha fin |
|---|---|
| | |

### Fase 9 — Calificaciones

- [ ] **API-E9-01** `POST /api/calificaciones` (exigir reserva `COMPLETADA`)
- [ ] **API-E9-02** `GET /api/calificaciones/mis-resenas`
- [ ] **API-E9-03** `GET /api/calificaciones/tenant`
- [ ] **API-E9-04** `GET /api/calificaciones/estacionamiento/:id`
- [ ] **API-E9-05** Impedir doble reseña por reserva

**DoD:** solo se puede calificar una reserva propia y completada, una vez.

| Fecha inicio | Fecha fin |
|---|---|
| | |

### Fase 10 — Reportes

- [ ] **API-E10-01** Decidir acceso de GENERAL_ADMIN a `/api/reports/general`
- [ ] **API-E10-02** Reemplazar KPIs y gráficos hardcodeados por consultas Prisma
- [ ] **API-E10-03** Exportación CSV/PDF (opcional pero recomendada)

**DoD:** dashboard 100 % derivado de la BD.

| Fecha inicio | Fecha fin |
|---|---|
| | |

### Fase 11 — No consumible todavía (bloqueada)

- [ ] `/api/pagos/*` — no existe
- [ ] `/api/reservas/:id/qr` — no existe
- [ ] `/api/reservas/check-in` — no existe
- [ ] `/api/reservas/check-out` — no existe
- [ ] `/api/garita/*` — no existe
- [ ] `/api/reports/export` — no existe
- [ ] Aprobación/rechazo documental — no existe

**DoD:** cada endpoint existe, está documentado en Swagger y tiene test e2e.

| Fecha inicio | Fecha fin |
|---|---|
| | |

---

## 4. P0 — Corregir antes de escribir pruebas

| ID | Tarea | Archivo | Estado |
|---|---|---|---|
| API-P0-01 | Login debe rechazar `isVerified=false` | `src/modules/auth/actions/login-auth.action.ts` | [ ] |
| API-P0-02 | Verify OTP debe pasar `PENDING_APPROVAL → ACTIVE` | `src/modules/auth/actions/verify-otp-auth.action.ts` | [ ] |
| API-P0-03 | `UsuariosController`: añadir `RolesGuard` + `@Roles` | `src/modules/usuarios/controllers/usuarios.controller.ts` | [ ] |
| API-P0-04 | Bloquear autoescalada de `roleId`/`status` | `src/modules/usuarios/actions/update-usuario.action.ts` | [ ] |
| API-P0-05 | `GET /permissions` debe exigir JWT | `src/modules/roles/controllers/permissions.controller.ts` | [ ] |
| API-P0-06 | Corregir IDOR de operadores | `src/modules/estacionamientos/controllers/estacionamiento-operadores.controller.ts` | [ ] |
| API-P0-07 | `GET /reservas/:id` con `@Roles` | `src/modules/reservas/controllers/reservas.controller.ts` | [ ] |
| API-P0-08 | Normalizar `user.role?.name` en horarios de tenant | `src/modules/estacionamientos/controllers/tenant-horarios.controller.ts` | [ ] |
| API-P0-09 | `/catalogo` público (quitar guard de clase) | `src/modules/estacionamientos/controllers/estacionamientos.controller.ts` | [ ] |
| API-P0-10 | Decidir rol de `/reports/general` (SUPER_ADMIN vs GENERAL_ADMIN) | `src/modules/reports/controllers/reports.controller.ts` | [ ] |
| API-P0-11 | Seeder debe ejecutar superadmin | `prisma/seeders/index.ts` | [ ] |
| API-P0-12 | Arreglar `auth.controller.spec.ts` (DI) | `src/modules/auth/controllers/auth.controller.spec.ts` | [ ] |

**Fecha inicio:** ____ · **Fecha fin:** ____

---

## 5. Lógica de negocio inexistente

| ID | Funcionalidad | Evidencia | Estado |
|---|---|---|---|
| API-GAP-01 | Pagos (crear intención, confirmar, webhook) | `Pago`/`EstadoPago` sin referencias en `src/` | [ ] |
| API-GAP-02 | Transiciones `CONFIRMADA/EN_CURSO/COMPLETADA` | Solo aparecen en cancelación y filtro de colisiones | [ ] |
| API-GAP-03 | QR firmado (HMAC/JWT corto) | `PARKINGO:RES:...` texto plano predecible | [ ] |
| API-GAP-04 | Check-in / Check-out | Sin endpoints ni acciones de garita | [ ] |
| API-GAP-05 | Disponibilidad de espacios ligada a reservas | `Espacio.estado` solo CRUD manual | [ ] |
| API-GAP-06 | Liberación automática de reservas vencidas | Sin cron/job | [ ] |
| API-GAP-07 | Reportes reales | `Math.max(48, …)`, `'38.420'`, `'Bs. 48.290,50'` | [ ] |
| API-GAP-08 | Revisión documental | Enum existe, sin endpoint | [ ] |
| API-GAP-09 | Notificaciones (aprobación/rechazo/cancelación) | Mailer solo OTP | [ ] |
| API-GAP-10 | Foto de perfil | `User.photoUrl` sin endpoint | [ ] |
| API-GAP-11 | Exportación de reportes | No existe | [ ] |

**Fecha inicio:** ____ · **Fecha fin:** ____

---

## 6. Método de pruebas de integración

**Stack:** Vitest + Supertest + PostgreSQL dedicado (`parkingo_test`). Sin mocks de Prisma: se prueba SQL real, transacciones y constraints.

### 6.1 Estructura propuesta

```
test/
├── e2e/
│   ├── setup/
│   │   ├── global-setup.ts        # prisma db push contra parkingo_test
│   │   ├── app.factory.ts         # crea app con los MISMOS pipes/prefijo que main.ts
│   │   ├── db.ts                  # truncate entre suites (orden inverso a FKs)
│   │   ├── auth.helper.ts         # token por rol
│   │   └── fixtures.ts            # tenant, estacionamiento, niveles, espacios, tarifas
│   ├── 01-auth.e2e-spec.ts
│   ├── 02-rbac.e2e-spec.ts
│   ├── 03-tenants.e2e-spec.ts
│   ├── 04-estructura.e2e-spec.ts
│   ├── 05-catalogo.e2e-spec.ts
│   ├── 06-vehiculos.e2e-spec.ts
│   ├── 07-reservas.e2e-spec.ts
│   ├── 08-calificaciones.e2e-spec.ts
│   └── 09-reports.e2e-spec.ts
```

### 6.2 Reglas clave

1. **`app.factory.ts` replica `main.ts`**: mismas `ValidationPipe({ whitelist, forbidNonWhitelisted, transform })` y `setGlobalPrefix('api')`. Sin eso, las pruebas no ven los mismos 400.
2. **`DATABASE_URL=postgresql://…/parkingo_test`** exportada **antes** de importar `AppModule` (el `PrismaService` lee `process.env` en el constructor).
3. **`globalSetup`** ejecuta `prisma db push --skip-generate` y el seed sobre la BD de test.
4. **Aislamiento:** truncar en `beforeEach` en orden inverso a las FKs (`calificaciones → pagos → reservaciones → vehiculos → espacios → niveles → tarifas → …`). No compartir estado en `beforeAll`.
5. **Helper de auth:**
   ```ts
   export async function tokenFor(role: RoleName) { /* register o prisma.user.create + login */ }
   export function as(req, token) { return req.set('Authorization', `Bearer ${token}`); }
   ```
   Para roles documentados, sembrar el usuario directo con Prisma + bcrypt.
6. **Matriz RBAC automatizada** con `it.each([método, ruta, rol, statusEsperado])`: cubre los 51 endpoints de golpe.
7. **Casos borde obligatorios en reservas:** colisión 409, `inicio >= fin` 400, espacio de otro tenant 403/404, servicio inexistente 400, doble cancelación 400/404, `GET /:id` ajeno 403.
8. **Uploads** a un tmp por suite; limpiar después.
9. **Coverage gate:** 60 % de *branch* sobre `actions/` y `repositories/`.

### 6.3 Tareas de testing

- [ ] **API-T-01** Crear `test/e2e/setup/app.factory.ts`
- [ ] **API-T-02** Crear `test/e2e/setup/global-setup.ts`
- [ ] **API-T-03** Crear `test/e2e/setup/db.ts`
- [ ] **API-T-04** Crear `test/e2e/setup/auth.helper.ts`
- [ ] **API-T-05** Crear `test/e2e/setup/fixtures.ts`
- [ ] **API-T-06** Spec 01 auth
- [ ] **API-T-07** Spec 02 RBAC (matriz 51 endpoints)
- [ ] **API-T-08** Spec 03 tenants
- [ ] **API-T-09** Spec 04 estructura
- [ ] **API-T-10** Spec 05 catálogo
- [ ] **API-T-11** Spec 06 vehículos
- [ ] **API-T-12** Spec 07 reservas
- [ ] **API-T-13** Spec 08 calificaciones
- [ ] **API-T-14** Spec 09 reportes
- [ ] **API-T-15** `npm run test:e2e` en verde
- [ ] **API-T-16** Coverage ≥ 60 % branch en actions/repositories

**DoD:** `npm run test:e2e` pasa completo contra una BD limpia, sin intervención manual.

| Fecha inicio | Fecha fin |
|---|---|
| | |

---

## 7. Pulido de diseño final

- [ ] **API-P-01** Unificar envelopes (`{ data, meta? }` o el de auth) con interceptor global
- [ ] **API-P-02** Paginación y filtros en `usuarios`, `tenants`, `reservas`, `admin/estacionamientos`, `calificaciones`
- [ ] **API-P-03** `ParseUUIDPipe` en todos los `:id`
- [ ] **API-P-04** Eliminar `any`; tipar `AuthenticatedUser { id, role, tenantId? }`
- [ ] **API-P-05** Normalizar identidad (`user.id` vs `user.userId` vs `payload.sub`)
- [ ] **API-P-06** Errores de dominio estables (`RESERVA_YA_CANCELADA`, `ESPACIO_NO_DISPONIBLE`)
- [ ] **API-P-07** Completar Swagger (`/api/docs`) con todos los `@ApiResponse`
- [ ] **API-P-08** Definir timezone (`America/La_Paz`) y validar reservas por zona del tenant
- [ ] **API-P-09** Generar migración base y pasar a `prisma migrate deploy` en CI
- [ ] **API-P-10** Unificar naming de carpetas/archivos y mensajes en español

**Fecha inicio:** ____ · **Fecha fin:** ____

---

## 8. Roadmap por etapas

| Etapa | Contenido | Bloquea a | Estado | Inicio | Fin |
|---|---|---|---|---|---|
| E1 — Sanear | Los 12 P0 + seeder superadmin + `configureApp()` | Todo | [ ] | | |
| E2 — Suite base | `app.factory`, `db`, `auth.helper`, fixtures, RBAC, specs 01–06 | E3 | [ ] | | |
| E3 — Reservas cerradas | Spec 07 + transiciones + `Espacio.estado` transaccional | E4 | [ ] | | |
| E4 — Pagos | Módulo `pagos`, `PENDIENTE_PAGO → CONFIRMADA` | E5 | [ ] | | |
| E5 — QR + Garita | QR firmado, check-in/out, `PARKING_OPERATOR` real | E6 | [ ] | | |
| E6 — Reportes | KPIs desde Prisma, export, decisión GENERAL_ADMIN | — | [ ] | | |
| E7 — Pulido | Envelopes, paginación, Swagger, migración base | Entrega | [ ] | | |

**Regla de oro:** no empezar E3 sin E1 y E2 terminados. Hoy una prueba de reservas "pasa" pero valida un flujo que en producción deja el espacio ocupado para siempre.

---

## 9. Definición de Terminado global (API)

El backend se considera **terminado** cuando se cumplen TODOS:

- [ ] Los 12 P0 están cerrados y verificados con test.
- [ ] `npm run test:e2e` pasa sobre BD limpia.
- [ ] Matriz RBAC de los 51 endpoints en verde.
- [ ] Flujo reserva completo: cotizar → crear → pagar → confirmar → check-in → check-out → calificar.
- [ ] `Espacio.estado` se actualiza y libera automáticamente.
- [ ] Reportes 100 % reales.
- [ ] Swagger refleja todos los endpoints.
- [ ] Existe migración base y `prisma migrate deploy` funciona en entorno limpio.
- [ ] No quedan `Math.max(48, …)` ni datos hardcodeados en respuestas de negocio.
- [ ] Documentación actualizada (este archivo + README).

**Fecha de cumplimiento:** ____

---

## 10. Acta de cierre

| Campo | Valor |
|---|---|
| Fecha de inicio del plan | 2026-11-06 |
| Fecha de cierre del backend | ____ |
| Cerrado por | ____ |
| Commit/tag de cierre | ____ |
| Observaciones | ____ |

---

## Anexo A — Comandos útiles

```bash
# Backend
cd /home/diego/dev/parkingo_web/parkingo-api
npx prisma generate
npx prisma db push
npm run seed
npx tsc --noEmit
npm run test
npm run test:e2e
npm run start:dev
# Swagger: http://localhost:3000/api/docs
```

## Anexo B — Estado de la BD (2026-11-06)

- 17 tablas: `Permission`, `Role`, `User`, `_PermissionToRole`, `croquis`, `email_verification_tokens`, `espacios`, `estacionamientos`, `estacionamientos_horarios`, `fotos`, `horarios`, `niveles`, `servicios_extras`, `tarifas`, `tenants`, `terminos_condiciones`, `user_verification_documents`.
- 10 enums: `DiaSemana`, `DocumentVerificationStatus`, `EstadoEspacio`, `EstadoEstacionamiento`, `EstadoTarifa`, `ModalidadTarifa`, `TenantStatus`, `TipoEspacio`, `UserGender`, `UserStatus`.
- No existe `_prisma_migrations`: se usa `prisma db push`.
