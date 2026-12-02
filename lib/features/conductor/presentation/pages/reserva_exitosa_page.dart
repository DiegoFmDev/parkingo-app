import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../widgets/mis_reservas_tab.dart';

class ReservaExitosaPage extends StatefulWidget {
  final String parqueoNombre;
  final String plazaSeleccionada;
  final String horaEntrada;
  final String horaSalida;
  final double totalPagado;

  const ReservaExitosaPage({
    super.key,
    required this.parqueoNombre,
    required this.plazaSeleccionada,
    required this.horaEntrada,
    required this.horaSalida,
    required this.totalPagado,
  });

  @override
  State<ReservaExitosaPage> createState() => _ReservaExitosaPageState();
}

class _ReservaExitosaPageState extends State<ReservaExitosaPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );
    
    // Iniciar animación después de un pequeño delay
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _fadeController.forward();
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Animación de éxito
                        SizedBox(
                          width: 200,
                          height: 200,
                          child: Lottie.asset(
                            'assets/animations/Success.json',
                            repeat: false,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Título
                        const Text(
                          '¡Reserva Confirmada!',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF131B2E),
                            letterSpacing: -0.5,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 12),

                        // Subtítulo
                        Text(
                          'Tu espacio en ${widget.parqueoNombre} está reservado',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color(0xFF707A6F),
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 32),

                        // Card con detalles
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2F3FF),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFF7CF994).withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                          child: Column(
                            children: [
                              _buildDetalle(
                                Icons.local_parking,
                                'Plaza Asignada',
                                widget.plazaSeleccionada,
                              ),
                              const SizedBox(height: 16),
                              _buildDetalle(
                                Icons.schedule,
                                'Horario',
                                '${widget.horaEntrada} - ${widget.horaSalida}',
                              ),
                              const SizedBox(height: 16),
                              _buildDetalle(
                                Icons.payment,
                                'Total Pagado',
                                'Bs ${widget.totalPagado.toStringAsFixed(2)}',
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Mensaje informativo
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF7CF994).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.info_outline,
                                size: 20,
                                color: Color(0xFF006E2D),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Presenta tu comprobante digital en la garita de entrada',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: const Color(0xFF004520).withOpacity(0.9),
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Botones de acción
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Column(
                  children: [
                    // Botón ver comprobante
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (context) => const Scaffold(
                                body: MisReservasTab(),
                              ),
                            ),
                            (route) => route.isFirst,
                          );
                        },
                        icon: const Icon(Icons.receipt_long, size: 22),
                        label: const Text(
                          'Ver Comprobante de Garita',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.1,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0D5F30),
                          foregroundColor: Colors.white,
                          elevation: 4,
                          shadowColor: const Color(0xFF0D5F30).withOpacity(0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Botón volver al inicio
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).popUntil((route) => route.isFirst);
                        },
                        icon: const Icon(Icons.home_outlined, size: 20),
                        label: const Text(
                          'Volver al Inicio',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF131B2E),
                          side: const BorderSide(
                            color: Color(0xFFBFC9BD),
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetalle(IconData icon, String label, String valor) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFF0D5F30).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 20,
            color: const Color(0xFF0D5F30),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF707A6F),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                valor,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF131B2E),
                  letterSpacing: -0.1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
