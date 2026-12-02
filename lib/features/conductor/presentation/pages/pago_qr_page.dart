import 'package:flutter/material.dart';
import 'reserva_exitosa_page.dart';

class PagoQRPage extends StatefulWidget {
  final String parqueoNombre;
  final String plazaSeleccionada;
  final String vehiculoPlaca;
  final String vehiculoNombre;
  final int horasSeleccionadas;
  final String horaEntrada;
  final String horaSalida;
  final double totalPagar;

  const PagoQRPage({
    super.key,
    required this.parqueoNombre,
    required this.plazaSeleccionada,
    required this.vehiculoPlaca,
    required this.vehiculoNombre,
    required this.horasSeleccionadas,
    required this.horaEntrada,
    required this.horaSalida,
    required this.totalPagar,
  });

  @override
  State<PagoQRPage> createState() => _PagoQRPageState();
}

class _PagoQRPageState extends State<PagoQRPage> {
  bool _comprobanteSubido = false;
  final PageController _pageController = PageController();
  int _paginaActual = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // Abre el QR ampliado en un dialog fullscreen
  void _abrirQRGrande() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.85),
      builder: (context) => GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: const EdgeInsets.all(24),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.qr_code_2,
                        size: 280,
                        color: Color(0xFF131B2E),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        widget.parqueoNombre,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF131B2E),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Bs ${widget.totalPagar.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0D5F30),
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const Text(
                  'Toca en cualquier lugar para cerrar',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Navega a la pantalla de éxito con animación
  void _confirmarReserva() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => ReservaExitosaPage(
          parqueoNombre: widget.parqueoNombre,
          plazaSeleccionada: widget.plazaSeleccionada,
          horaEntrada: widget.horaEntrada,
          horaSalida: widget.horaSalida,
          totalPagado: widget.totalPagar,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0.0, 1.0);
          const end = Offset.zero;
          const curve = Curves.easeInOut;

          var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);

          return SlideTransition(
            position: offsetAnimation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final safePadding = MediaQuery.of(context).padding;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FF),
      body: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.only(
              top: safePadding.top + 8,
              left: 16,
              right: 16,
              bottom: 8,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF8FF).withOpacity(0.95),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    size: 22,
                    color: Color(0xFF0D5F30),
                  ),
                ),
                const Expanded(
                  child: Text(
                    'Confirmar Pago',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF131B2E),
                      letterSpacing: -0.1,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF7CF994).withOpacity(0.3),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.pending, size: 15, color: Color(0xFF004520)),
                      SizedBox(width: 4),
                      Text(
                        'Pendiente',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF004520),
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Info reserva compacta
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: _buildInfoReservaCompacta(),
          ),

          const SizedBox(height: 12),

          // Indicador de páginas
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(2, (i) {
              final isActive = i == _paginaActual;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: isActive ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isActive
                      ? const Color(0xFF0D5F30)
                      : const Color(0xFFBFC9BD),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),

          const SizedBox(height: 8),

          // Indicación swipe
          Text(
            _paginaActual == 0
                ? 'Desliza para subir tu comprobante'
                : 'Desliza para ver el QR',
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF707A6F),
              letterSpacing: 0.2,
            ),
          ),

          const SizedBox(height: 8),

          // PageView: QR y Comprobante en el mismo espacio
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (i) => setState(() => _paginaActual = i),
              children: [
                // Página 1: QR
                SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: _buildQRSection(),
                ),

                // Página 2: Subir comprobante
                SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: _buildComprobanteSection(),
                ),
              ],
            ),
          ),

          // Botón confirmar
          _buildBottomButton(),
        ],
      ),
    );
  }

  Widget _buildInfoReservaCompacta() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0D5F30),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.parqueoNombre,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    letterSpacing: -0.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _buildInfoChip(
                        Icons.pin_drop, widget.plazaSeleccionada),
                    const SizedBox(width: 8),
                    _buildInfoChip(
                        Icons.directions_car, widget.vehiculoPlaca),
                    const SizedBox(width: 8),
                    _buildInfoChip(Icons.schedule,
                        '${widget.horaEntrada}-${widget.horaSalida}'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Bs ${widget.totalPagar.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF7CF994),
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: Colors.white60),
        const SizedBox(width: 3),
        Text(
          text,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.white70,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }

  Widget _buildQRSection() {
    return Column(
      children: [
        const Text(
          'Escanea para Pagar',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF131B2E),
            letterSpacing: -0.1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'QR Simple Bolivia · ${widget.parqueoNombre}',
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF707A6F),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),

        // QR tapeable que abre grande
        GestureDetector(
          onTap: _abrirQRGrande,
          child: Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(
                  Icons.qr_code_2,
                  size: 210,
                  color: Color(0xFF131B2E),
                ),
                // Hint "toca para ampliar"
                Positioned(
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF131B2E).withOpacity(0.7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.zoom_in,
                            size: 13, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          'Toca para ampliar',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Botones Descargar / Compartir
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('QR descargado en galería'),
                    backgroundColor: Color(0xFF006E2D),
                  ),
                ),
                icon: const Icon(Icons.download, size: 18),
                label: const Text('Descargar'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0D5F30),
                  side: const BorderSide(color: Color(0xFF0D5F30)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Compartir QR...'),
                    backgroundColor: Color(0xFF006E2D),
                  ),
                ),
                icon: const Icon(Icons.share, size: 18),
                label: const Text('Compartir'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0D5F30),
                  side: const BorderSide(color: Color(0xFF0D5F30)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Hint para deslizar
        GestureDetector(
          onTap: () => _pageController.animateToPage(1,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut),
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFEAEDFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.upload_file,
                    size: 18, color: Color(0xFF004520)),
                SizedBox(width: 8),
                Text(
                  'Ya pagué · Subir comprobante',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF004520),
                  ),
                ),
                SizedBox(width: 6),
                Icon(Icons.arrow_forward,
                    size: 16, color: Color(0xFF004520)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildComprobanteSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.upload_file, size: 22, color: Color(0xFF0D5F30)),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Subir Comprobante de Pago',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF131B2E),
                  letterSpacing: -0.1,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Después de pagar, sube una captura del comprobante de tu banco.',
          style: TextStyle(
            fontSize: 13,
            color: Color(0xFF707A6F),
            height: 1.4,
          ),
        ),
        const SizedBox(height: 20),

        if (_comprobanteSubido)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF7CF994).withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: const Color(0xFF006E2D), width: 1.5),
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.receipt_long,
                      size: 28, color: Color(0xFF006E2D)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Comprobante subido',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF005320),
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'comprobante_pago.jpg',
                        style: TextStyle(
                            fontSize: 12, color: Color(0xFF005320)),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () =>
                      setState(() => _comprobanteSubido = false),
                  icon: const Icon(Icons.close,
                      color: Color(0xFF005320), size: 20),
                ),
              ],
            ),
          )
        else
          GestureDetector(
            onTap: () => setState(() => _comprobanteSubido = true),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFBFC9BD),
                  width: 1.5,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEAEDFF),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add_photo_alternate,
                        size: 32, color: Color(0xFF004520)),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Seleccionar imagen',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF004520),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'JPG, PNG · Máx 5 MB',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF707A6F),
                    ),
                  ),
                ],
              ),
            ),
          ),

        const SizedBox(height: 16),

        // Volver al QR
        GestureDetector(
          onTap: () => _pageController.animateToPage(0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.arrow_back, size: 15, color: Color(0xFF707A6F)),
              SizedBox(width: 4),
              Text(
                'Volver al QR',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF707A6F),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomButton() {
    final safePadding = MediaQuery.of(context).padding;

    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: safePadding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF8FF).withOpacity(0.95),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _comprobanteSubido ? _confirmarReserva : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D5F30),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFFBFC9BD),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.check_circle_outline, size: 20),
                  SizedBox(width: 10),
                  Text(
                    'Enviar y Confirmar Reserva',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!_comprobanteSubido) ...[
            const SizedBox(height: 6),
            const Text(
              'Sube el comprobante para continuar',
              style: TextStyle(fontSize: 11, color: Color(0xFF707A6F)),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
