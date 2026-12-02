/// 🔐 Credenciales Mock para Testing
/// 
/// Sistema de login con diferentes roles para navegar
/// a las pantallas correspondientes según el tipo de usuario.

enum UserRole {
  conductor,
  propietario,
  operador,
  admin,
}

class MockUser {
  final String email;
  final String password;
  final UserRole role;
  final String nombre;
  final String? avatar;

  const MockUser({
    required this.email,
    required this.password,
    required this.role,
    required this.nombre,
    this.avatar,
  });
}

/// 📋 Credenciales de prueba por rol
class MockCredentials {
  static const List<MockUser> users = [
    // 🚗 CONDUCTOR
    MockUser(
      email: 'conductor@parkingo.com',
      password: '123456',
      role: UserRole.conductor,
      nombre: 'Juan Pérez',
      avatar: 'https://i.pravatar.cc/150?img=12',
    ),
    MockUser(
      email: 'conductor2@parkingo.com',
      password: '123456',
      role: UserRole.conductor,
      nombre: 'María García',
      avatar: 'https://i.pravatar.cc/150?img=5',
    ),
    
    // 🏠 PROPIETARIO/ANFITRIÓN
    MockUser(
      email: 'propietario@parkingo.com',
      password: '123456',
      role: UserRole.propietario,
      nombre: 'Carlos Rodríguez',
      avatar: 'https://i.pravatar.cc/150?img=33',
    ),
    MockUser(
      email: 'anfitrion@parkingo.com',
      password: '123456',
      role: UserRole.propietario,
      nombre: 'Ana López',
      avatar: 'https://i.pravatar.cc/150?img=10',
    ),
    
    // 👨‍💼 OPERADOR
    MockUser(
      email: 'operador@parkingo.com',
      password: '123456',
      role: UserRole.operador,
      nombre: 'Roberto Sánchez',
      avatar: 'https://i.pravatar.cc/150?img=51',
    ),
    MockUser(
      email: 'garita@parkingo.com',
      password: '123456',
      role: UserRole.operador,
      nombre: 'Pedro Martínez',
      avatar: 'https://i.pravatar.cc/150?img=68',
    ),
    
    // 👑 ADMINISTRADOR
    MockUser(
      email: 'admin@parkingo.com',
      password: '123456',
      role: UserRole.admin,
      nombre: 'Diego Administrador',
      avatar: 'https://i.pravatar.cc/150?img=70',
    ),
    MockUser(
      email: 'superadmin@parkingo.com',
      password: '123456',
      role: UserRole.admin,
      nombre: 'Super Admin',
      avatar: 'https://i.pravatar.cc/150?img=15',
    ),
  ];

  /// Buscar usuario por email y password
  static MockUser? findUser(String email, String password) {
    try {
      return users.firstWhere(
        (user) => user.email == email && user.password == password,
      );
    } catch (e) {
      return null;
    }
  }

  /// Validar credenciales
  static bool validate(String email, String password) {
    return findUser(email, password) != null;
  }

  /// Obtener rol del usuario
  static UserRole? getUserRole(String email, String password) {
    final user = findUser(email, password);
    return user?.role;
  }

  /// Obtener nombre del usuario
  static String? getUserName(String email, String password) {
    final user = findUser(email, password);
    return user?.nombre;
  }

  /// Obtener todos los usuarios de un rol específico
  static List<MockUser> getUsersByRole(UserRole role) {
    return users.where((user) => user.role == role).toList();
  }
}

/// 📖 Guía de Credenciales para Testing
class CredentialsGuide {
  static const String guide = '''
╔══════════════════════════════════════════════════════════════╗
║               🔐 CREDENCIALES MOCK PARKINGO                  ║
╚══════════════════════════════════════════════════════════════╝

🚗 CONDUCTOR (Navega a: Conductor Home con 4 tabs)
   Email:    conductor@parkingo.com
   Password: 123456
   
   Email:    conductor2@parkingo.com
   Password: 123456

───────────────────────────────────────────────────────────────

🏠 PROPIETARIO/ANFITRIÓN (Navega a: Propietario Dashboard)
   Email:    propietario@parkingo.com
   Password: 123456
   
   Email:    anfitrion@parkingo.com
   Password: 123456

───────────────────────────────────────────────────────────────

👨‍💼 OPERADOR (Navega a: Operador Panel)
   Email:    operador@parkingo.com
   Password: 123456
   
   Email:    garita@parkingo.com
   Password: 123456

───────────────────────────────────────────────────────────────

👑 ADMINISTRADOR (Navega a: Admin Dashboard)
   Email:    admin@parkingo.com
   Password: 123456
   
   Email:    superadmin@parkingo.com
   Password: 123456

═══════════════════════════════════════════════════════════════

⚠️  NOTA: Todas las contraseñas son "123456"

═══════════════════════════════════════════════════════════════
''';

  static void printGuide() {
    print(guide);
  }
}
