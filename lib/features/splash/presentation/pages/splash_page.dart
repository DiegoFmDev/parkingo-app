import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../guest/presentation/pages/guest_home_page.dart';

/// 🚀 Pantalla: Splash ParkinGo
/// 
/// **Diseño:**
/// - Basado en HTML design compartido
/// - Fondo con gradiente radial + grid de calles
/// - Órbita animada con rotación
/// - Logo compuesto: cruz + carro + wordmark
/// - Barra de progreso con animación
/// - Status text dinámico
/// - Transición suave a AuthPage
/// 
/// **Animaciones:**
/// - Cruz: fade in + translateY + scale (1s)
/// - Carro: fade in + translateX (1.1s delay 0.28s)
/// - Wordmark: fade in + translateY (0.85s delay 0.7s)
/// - Tagline: fade in + translateY (0.8s delay 1s)
/// - Progress bar: scaleX (3.6s ease-in-out)
/// - Órbita: rotación continua (80s linear infinite)

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late AnimationController _crossController;
  late AnimationController _carController;
  late AnimationController _wordmarkController;
  late AnimationController _taglineController;
  late AnimationController _progressController;
  late AnimationController _orbitController;

  late Animation<double> _crossOpacity;
  late Animation<Offset> _crossOffset;
  late Animation<double> _crossScale;

  late Animation<double> _carOpacity;
  late Animation<Offset> _carOffset;

  late Animation<double> _wordmarkOpacity;
  late Animation<Offset> _wordmarkOffset;

  late Animation<double> _taglineOpacity;
  late Animation<Offset> _taglineOffset;

  late Animation<double> _progressValue;

  String _statusText = '';

  @override
  void initState() {
    super.initState();

    // Controllers
    _crossController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _carController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _wordmarkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );

    _taglineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );

    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 80),
    )..repeat();

    // Animations
    _crossOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _crossController, curve: Curves.easeOut),
    );

    // Cruz cae de arriba: translateY(-18px) = -0.12 (negativo = arriba)
    _crossOffset = Tween<Offset>(
      begin: const Offset(0, -0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _crossController, curve: Curves.easeOut));

    _crossScale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _crossController, curve: Curves.easeOut),
    );

    _carOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _carController, curve: Curves.easeOut),
    );

    // Carro viene de la izquierda: translateX(-55px) = -0.35
    _carOffset = Tween<Offset>(
      begin: const Offset(-0.35, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _carController, curve: Curves.easeOut));

    _wordmarkOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _wordmarkController, curve: Curves.easeOut),
    );

    // Wordmark sube desde abajo: translateY(12px) = +0.08 (positivo = abajo)
    _wordmarkOffset = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _wordmarkController, curve: Curves.easeOut));

    _taglineOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _taglineController, curve: Curves.easeOut),
    );

    // Tagline también sube desde abajo: translateY(12px) = +0.08
    _taglineOffset = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _taglineController, curve: Curves.easeOut));

    _progressValue = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    );

    // Iniciar secuencia
    _startAnimationSequence();
  }

  Future<void> _startAnimationSequence() async {
    // Cruz
    _crossController.forward();

    // Carro (delay 280ms)
    await Future.delayed(const Duration(milliseconds: 280));
    _carController.forward();

    // Wordmark (delay 700ms desde inicio)
    await Future.delayed(const Duration(milliseconds: 420));
    _wordmarkController.forward();

    // Tagline (delay 1000ms desde inicio)
    await Future.delayed(const Duration(milliseconds: 300));
    _taglineController.forward();

    // Progress bar empieza inmediatamente
    _progressController.forward();

    // Status text updates
    _updateStatusText();

    // Esperar a que termine el progress y navegar
    await Future.delayed(const Duration(milliseconds: 3600));
    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const GuestHomePage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );
    }
  }

  void _updateStatusText() {
    final statuses = [
      '',
      'Conectando con Santa Cruz...',
      'Cargando parqueos disponibles...',
      'Verificando disponibilidad...',
      'Preparando tu experiencia...',
    ];

    int index = 0;
    Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 700));
      if (mounted && index < statuses.length) {
        setState(() => _statusText = statuses[index]);
        index++;
        return true;
      }
      return false;
    });
  }

  @override
  void dispose() {
    _crossController.dispose();
    _carController.dispose();
    _wordmarkController.dispose();
    _taglineController.dispose();
    _progressController.dispose();
    _orbitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.12),
            radius: 1.2,
            colors: [
              Color(0xFFFFFFFF),
              Color(0xFFF7F8F2),
              Color(0xFFE7EFDF),
            ],
            stops: [0.0, 0.48, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Grid de calles (map background)
            _buildMapGrid(),

            // Órbita animada
            _buildOrbit(),

            // Centro con logo
            Center(
              child: SizedBox(
                width: math.min(size.width * 0.8, 340),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo compuesto
                    _buildLogo(),

                    const SizedBox(height: 24),

                    // Tagline
                    _buildTagline(),

                    const SizedBox(height: 35),

                    // Progress bar
                    _buildProgressBar(),

                    const SizedBox(height: 15),

                    // Status text
                    _buildStatusText(),
                  ],
                ),
              ),
            ),

            // Footer
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildMapGrid() {
    return Positioned.fill(
      child: Transform.rotate(
        angle: -20 * math.pi / 180,
        child: Transform.scale(
          scale: 1.5,
          child: Opacity(
            opacity: 0.35,
            child: CustomPaint(
              painter: _MapGridPainter(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrbit() {
    return Center(
      child: RotationTransition(
        turns: _orbitController,
        child: Container(
          width: math.min(MediaQuery.of(context).size.width * 0.8, 650),
          height: math.min(MediaQuery.of(context).size.width * 0.8, 650),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFF096936).withOpacity(0.07),
              width: 1,
            ),
          ),
          child: Stack(
            children: [
              // Sombras concéntricas
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF096936).withOpacity(0.02),
                      blurRadius: 0,
                      spreadRadius: 80,
                    ),
                    BoxShadow(
                      color: const Color(0xFF096936).withOpacity(0.015),
                      blurRadius: 0,
                      spreadRadius: 160,
                    ),
                  ],
                ),
              ),
              // Anillo interno punteado (sin rotación)
              Center(
                child: Container(
                  margin: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF096936).withOpacity(0.09),
                      width: 1,
                      style: BorderStyle.solid,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return SizedBox(
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Cruz
          FadeTransition(
            opacity: _crossOpacity,
            child: SlideTransition(
              position: _crossOffset,
              child: ScaleTransition(
                scale: _crossScale,
                child: Image.asset(
                  'assets/images/splash/cross.png',
                  width: 250,
                  height: 250,
                  filterQuality: FilterQuality.high,
                ),
              ),
            ),
          ),

          // Carro
          FadeTransition(
            opacity: _carOpacity,
            child: SlideTransition(
              position: _carOffset,
              child: Padding(
                padding: const EdgeInsets.only(top: 35),
                child: Image.asset(
                  'assets/images/splash/car.png',
                  width: 500,
                  height: 250,
                  filterQuality: FilterQuality.high,
                ),
              ),
            ),
          ),

          // Wordmark
          FadeTransition(
            opacity: _wordmarkOpacity,
            child: SlideTransition(
              position: _wordmarkOffset,
              child: Padding(
                padding: const EdgeInsets.only(top: 45),
                child: Image.asset(
                  'assets/images/splash/wordmark.png',
                  width: 290,
                  filterQuality: FilterQuality.high,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagline() {
    return FadeTransition(
      opacity: _taglineOpacity,
      child: SlideTransition(
        position: _taglineOffset,
        child: const Text(
          'Estaciona simple en Santa Cruz',
          style: TextStyle(
            fontSize: 13,
            letterSpacing: 0.3,
            color: Color(0xFF607463),
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    return SizedBox(
      height: 3,
      width: 132,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Container(
          color: const Color(0xFFDCE6D9),
          child: AnimatedBuilder(
            animation: _progressValue,
            builder: (context, child) {
              return Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: _progressValue.value,
                  child: Container(
                    color: const Color(0xFF096936),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStatusText() {
    return SizedBox(
      height: 12,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: Text(
          _statusText,
          key: ValueKey<String>(_statusText),
          style: const TextStyle(
            fontSize: 10,
            letterSpacing: 2,
            color: Color(0xFF81917F),
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Positioned(
      bottom: 30 + MediaQuery.of(context).padding.bottom,
      left: 0,
      right: 0,
      child: const Text(
        'SANTA CRUZ, BOLIVIA',
        style: TextStyle(
          fontSize: 10,
          letterSpacing: 2,
          color: Color(0xFF8A9887),
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFCBD9C5)
      ..strokeWidth = 1;

    // Líneas verticales (cada 100px con gap de 100px)
    for (double x = 0; x < size.width; x += 200) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }

    // Líneas horizontales (cada 80px con gap de 80px)
    for (double y = 0; y < size.height; y += 160) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
