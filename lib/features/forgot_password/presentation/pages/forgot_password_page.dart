import 'package:flutter/material.dart';

/// 📱 Pantalla: Recuperar Contraseña
/// 
/// **Funcionalidad:**
/// - Input de correo electrónico
/// - Envío de código de recuperación
/// - Validación de correo
/// - Navegación a OTP para confirmar
/// 
/// **TODO:**
/// - [ ] Implementar UI de recuperación
/// - [ ] Campo de correo con validación
/// - [ ] Botón "Enviar código"
/// - [ ] Llamar API de recuperación
/// - [ ] Navegar a OTP verification
/// - [ ] Manejo de errores (correo no encontrado)
class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recuperar Contraseña')),
      body: const Center(
        child: Text('TODO: Implementar Forgot Password'),
      ),
    );
  }
}
