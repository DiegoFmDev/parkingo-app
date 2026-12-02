import 'package:flutter/material.dart';

/// 📱 Pantalla: Perfil de Usuario (Común)
/// 
/// **Funcionalidad:**
/// - Foto de perfil editable
/// - Datos personales (nombre, email, teléfono)
/// - Configuración de notificaciones
/// - Idioma
/// - Métodos de pago guardados
/// - Cerrar sesión
/// - Eliminar cuenta
/// 
/// **TODO:**
/// - [ ] Implementar UI de perfil
/// - [ ] Upload de foto con image_picker
/// - [ ] Formulario de datos personales
/// - [ ] Switches de notificaciones
/// - [ ] Lista de métodos de pago
/// - [ ] Confirmación de cerrar sesión
/// - [ ] Confirmación de eliminar cuenta
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mi Perfil')),
      body: const Center(
        child: Text('TODO: Implementar Profile'),
      ),
    );
  }
}
