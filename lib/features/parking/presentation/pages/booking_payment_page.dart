import 'package:flutter/material.dart';

/// 📱 Pantalla: Reserva y Pago QR
/// 
/// **Diseño HTML:** 2._reserva_y_pago_qr_simple/code.html
/// 
/// **Funcionalidad:**
/// - Resumen de reserva (fecha, hora, duración)
/// - Selección de vehículo
/// - Cálculo de precio
/// - Código QR para pago
/// - Timer de expiración QR (10 min)
/// - Confirmación de pago automática
/// - Navegación a Active Pass
/// 
/// **TODO:**
/// - [ ] Implementar UI según diseño HTML
/// - [ ] Formulario de reserva
/// - [ ] Selector de vehículos
/// - [ ] Generación QR de pago
/// - [ ] Timer countdown
/// - [ ] Polling de estado de pago
/// - [ ] Navegar a Active Pass tras pago
class BookingPaymentPage extends StatelessWidget {
  const BookingPaymentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reservar y Pagar')),
      body: const Center(
        child: Text('TODO: Implementar Booking & Payment'),
      ),
    );
  }
}
