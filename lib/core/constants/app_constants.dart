/// Constantes globales de la aplicación ParkinGo
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'ParkinGo';
  static const String appVersion = '2.4.0';
  static const String appTagline = 'Red Inteligente de Parqueos';
  static const String location = 'Santa Cruz de la Sierra';
  static const String locationShort = 'SCZ';

  // Spacing Values (según diseño)
  static const double spaceXs = 4.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 12.0;
  static const double spaceLg = 16.0;
  static const double spaceXl = 24.0;
  static const double margin = 16.0;
  static const double gutter = 16.0;

  // Border Radius
  static const double radiusSm = 4.0;
  static const double radiusMd = 8.0;
  static const double radiusLg = 12.0;
  static const double radiusXl = 16.0;
  static const double radiusFull = 9999.0;

  // Icon Sizes
  static const double iconSizeSm = 16.0;
  static const double iconSizeMd = 20.0;
  static const double iconSizeLg = 24.0;
  static const double iconSizeXl = 28.0;

  // Animation Durations
  static const Duration animationShort = Duration(milliseconds: 200);
  static const Duration animationMedium = Duration(milliseconds: 300);
  static const Duration animationLong = Duration(milliseconds: 500);

  // Anillos de Santa Cruz (para referencias geográficas)
  static const List<String> anillos = [
    '1er Anillo',
    '2do Anillo',
    '3er Anillo',
    '4to Anillo',
    '5to Anillo',
    '6to Anillo',
    '7mo Anillo',
    '8vo Anillo',
  ];

  // Zonas principales
  static const List<String> zonasPrincipales = [
    'Equipetrol',
    'Centro',
    'Casco Viejo',
    'Urubó',
    'Av. Cristo Redentor',
    'Av. Virgen de Cotoca',
  ];

  // Métodos de pago soportados
  static const List<String> metodosPago = [
    'QR Simple',
    'Tigo Money',
    'Transferencia Bancaria',
    'Efectivo en Garita',
  ];

  // Estados de plaza
  static const String plazaLibre = 'libre';
  static const String plazaOcupada = 'ocupada';
  static const String plazaReservada = 'reservada';
  static const String plazaMantenimiento = 'mantenimiento';

  // Estados de reserva
  static const String reservaPendiente = 'pendiente';
  static const String reservaActiva = 'activa';
  static const String reservaCompletada = 'completada';
  static const String reservaCancelada = 'cancelada';

  // Roles de usuario
  static const String rolConductor = 'conductor';
  static const String rolPropietario = 'propietario';
  static const String rolOperador = 'operador';
  static const String rolAdministrador = 'administrador';

  // API Endpoints (Mock - TODO: Reemplazar con URLs reales)
  static const String baseUrl = 'https://api.parkingo.bo';
  static const String apiVersion = 'v1';
  
  // TODO: [Backend] Configurar URLs de API producción
  static const String apiAuth = '/auth';
  static const String apiParkings = '/parkings';
  static const String apiReservations = '/reservations';
  static const String apiPayments = '/payments';
  static const String apiUsers = '/users';
  static const String apiVehicles = '/vehicles';
  static const String apiOperators = '/operators';
  static const String apiPayouts = '/payouts';

  // Keys de SharedPreferences
  static const String keyAuthToken = 'auth_token';
  static const String keyUserId = 'user_id';
  static const String keyUserRole = 'user_role';
  static const String keyUserEmail = 'user_email';
  static const String keyUserPhone = 'user_phone';
  static const String keySelectedVehicle = 'selected_vehicle';
  static const String keyOnboardingComplete = 'onboarding_complete';

  // Validaciones
  static const int phoneLength = 8; // Teléfono boliviano
  static const String phonePrefix = '+591';
  static const int placaLength = 8; // XXXX-XXX formato boliviano
  static const double tarifaMinima = 2.0; // Bs
  static const double tarifaMaxima = 50.0; // Bs por hora
  static const int minutosFraccion = 15; // Fracción mínima de tiempo

  // Límites de paginación
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration qrExpiration = Duration(minutes: 5);
  static const Duration splashDuration = Duration(seconds: 3);

  // Mensajes de error comunes
  static const String errorGeneral = 'Ocurrió un error inesperado';
  static const String errorNetwork = 'Sin conexión a internet';
  static const String errorAuth = 'Sesión expirada. Por favor inicia sesión nuevamente';
  static const String errorNotFound = 'Recurso no encontrado';
  static const String errorServer = 'Error del servidor. Intenta más tarde';

  // Mensajes de éxito
  static const String successReservation = 'Reserva confirmada exitosamente';
  static const String successPayment = 'Pago procesado correctamente';
  static const String successPayout = 'Retiro solicitado exitosamente';
  static const String successUpdate = 'Cambios guardados correctamente';
}
