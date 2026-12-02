# Credenciales de prueba

Usuarios de demostración para recorrer la app sin crear cuentas.
**Todos usan la contraseña `123456`.**

> Son datos de ejemplo, no usuarios reales. Antes de publicar la app hay que
> quitar `lib/core/constants/mock_credentials.dart` del flujo de login.

## Conductor

Entra a `ConductorHomePage` con cinco pestañas: Explorar, Buscar, Pases,
Soporte y Perfil.

| Nombre | Correo | Contraseña |
|---|---|---|
| Juan Pérez | `conductor@parkingo.com` | `123456` |
| María García | `conductor2@parkingo.com` | `123456` |

Qué se puede probar: mapa con parqueos, filtros, detalle y croquis, reserva,
pago con QR, pase activo con contador, vehículos, historial y soporte.

## Propietario / Anfitrión

Entra a `PropietarioDashboardPage` (página base).

| Nombre | Correo | Contraseña |
|---|---|---|
| Carlos Rodríguez | `propietario@parkingo.com` | `123456` |
| Ana López | `anfitrion@parkingo.com` | `123456` |

## Operador de garita

Entra a `OperadorPanelPage` (página base).

| Nombre | Correo | Contraseña |
|---|---|---|
| Roberto Sánchez | `operador@parkingo.com` | `123456` |
| Pedro Martínez | `garita@parkingo.com` | `123456` |

## Administrador

Entra a `AdminDashboardPage` (página base).

| Nombre | Correo | Contraseña |
|---|---|---|
| Diego Admin | `admin@parkingo.com` | `123456` |
| Super Admin | `superadmin@parkingo.com` | `123456` |

## Dónde está definido

`lib/core/constants/mock_credentials.dart` contiene:

- `enum UserRole` — conductor, propietario, operador, admin.
- `MockUser` — nombre, correo, contraseña, rol, avatar.
- `MockCredentials` — la lista de los ocho usuarios y la validación de login.
- `CredentialsGuide` — texto que muestra el diálogo de ayuda de la app.

La `AuthPage` incluye un botón **“?”** que abre ese diálogo, lista los roles y
permite rellenar el correo con un toque.

## Cómo probar la API real

El registro sí puede usar el backend:

```bash
flutter run --dart-define=API_BASE_URL=http://<host>:3000/api
```

Sin ese parámetro, la app apunta al servidor de desarrollo configurado por
defecto en `lib/core/config/api_config.dart`.
