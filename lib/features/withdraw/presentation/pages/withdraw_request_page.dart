import 'package:flutter/material.dart';

/// 📱 Pantalla: Solicitud de Retiro (Propietario)
/// 
/// **Diseño HTML:** 11._anfitri_n_solicitud_de_retiro_y_liquidaci_n/code.html
/// 
/// **Funcionalidad:**
/// - Saldo disponible
/// - Monto mínimo de retiro
/// - Selección de cuenta bancaria
/// - Historial de retiros previos
/// - Estados de solicitud (pendiente, aprobado)
/// - Formulario de solicitud
/// 
/// **TODO:**
/// - [ ] Implementar UI según diseño HTML
/// - [ ] Display de saldo con formato
/// - [ ] Selector de cuenta bancaria
/// - [ ] Validación de monto mínimo
/// - [ ] Lista de retiros con estados
/// - [ ] Confirmación de solicitud
class WithdrawRequestPage extends StatelessWidget {
  const WithdrawRequestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Solicitar Retiro')),
      body: const Center(
        child: Text('TODO: Implementar Withdraw Request'),
      ),
    );
  }
}
