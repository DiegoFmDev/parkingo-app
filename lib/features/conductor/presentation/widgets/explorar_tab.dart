import 'package:flutter/material.dart';
import 'dart:math' as math;

/// 🗺️ Tab: Explorar Parqueos
/// 
/// Pantalla principal del conductor con mapa interactivo de Santa Cruz,
/// búsqueda, filtros y bottom sheet con parqueos disponibles.
/// Diseño basado en Apple Maps con header flotante y scroll ocultando bottom nav.

class ExplorarTab extends StatefulWidget {
  const ExplorarTab({super.key});

  @override
  State<ExplorarTab> createState() => _ExplorarTabState();
}

class _ExplorarTabState extends State<ExplorarTab> with SingleTickerProviderStateMixin {
  String _selectedModalidad = 'hora';
  int? _selectedPinIndex; // null = muestra "más cercano" por defecto
  late AnimationController _pulseController;
  final ScrollController _scrollController = ScrollController();
  bool _isNavBarVisible = true;

  // Data de parqueos con coordenadas visuales
  final List<Map<String, dynamic>> _parqueos = [
    {
      'nombre': 'Equipetrol Norte - Torre Empresarial',
      'precio_hora': 8,
      'precio_dia': 45,
      'precio_mes': 450,
      'disponibles': 18,
      'distancia': '450 m · 3 min',
      'rating': 4.8,
      'reviews': 128,
      'direccion': 'Calle Los Chacos esq. Av. San Martín',
      'fraccion': '15 minutos (Bs 2)',
      'top': 165.0,
      'left': 0.42,
    },
    {
      'nombre': 'Casco Viejo - Calle 24 de Septiembre',
      'precio_hora': 5,
      'precio_dia': 30,
      'precio_mes': 300,
      'disponibles': 3,
      'distancia': '1.2 km · 7 min',
      'rating': 4.5,
      'reviews': 89,
      'direccion': 'Calle 24 de Septiembre esq. Ayacucho',
      'fraccion': '30 minutos (Bs 3)',
      'top': 280.0,
      'left': 0.22,
    },
    {
      'nombre': 'Monseñor Rivero - Zona Cafés',
      'precio_hora': 7,
      'precio_dia': 40,
      'precio_mes': 400,
      'disponibles': 14,
      'distancia': '850 m · 5 min',
      'rating': 4.7,
      'reviews': 156,
      'direccion': 'Av. Monseñor Rivero entre 2do y 3er Anillo',
      'fraccion': '15 minutos (Bs 2)',
      'top': 230.0,
      'right': 0.24,
    },
    {
      'nombre': 'Urubó Bridge Connector',
      'precio_hora': 10,
      'precio_dia': 60,
      'precio_mes': 550,
      'disponibles': 0, // Lleno
      'distancia': '3.5 km · 12 min',
      'rating': 4.9,
      'reviews': 203,
      'direccion': 'Radial 26 km 8.5 - Urubó',
      'fraccion': '15 minutos (Bs 3)',
      'top': 125.0,
      'right': 0.14,
    },
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    // Listener para ocultar bottom nav al hacer scroll
    _scrollController.addListener(() {
      if (_scrollController.offset > 50 && _isNavBarVisible) {
        setState(() => _isNavBarVisible = false);
      } else if (_scrollController.offset <= 50 && !_isNavBarVisible) {
        setState(() => _isNavBarVisible = true);
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Map<String, dynamic> get _parqueoActual {
    if (_selectedPinIndex != null && _selectedPinIndex! < _parqueos.length) {
      return _parqueos[_selectedPinIndex!];
    }
    return _parqueos[0]; // Más cercano por defecto
  }

  int get _precioActual {
    switch (_selectedModalidad) {
      case 'dia':
        return _parqueoActual['precio_dia'];
      case 'mes':
        return _parqueoActual['precio_mes'];
      default:
        return _parqueoActual['precio_hora'];
    }
  }

  String get _unidadActual {
    switch (_selectedModalidad) {
      case 'dia':
        return '/ día (12 hrs)';
      case 'mes':
        return '/ mes completo';
      default:
        return '/ hora';
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final safePadding = MediaQuery.of(context).padding;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FF),
      extendBodyBehindAppBar: false,
      body: Stack(
        children: [
          // Contenido scrollable
          SingleChildScrollView(
            controller: _scrollController,
            physics: const ClampingScrollPhysics(), // Sin bouncing
            child: Column(
              children: [
                // Espacio para header fijo
                SizedBox(height: safePadding.top + 64),

                // === MAPA INTERACTIVO CON IMAGEN REAL ===
                Container(
                  width: double.infinity,
                  height: 520,
                  color: const Color(0xFFE2E7FF),
                  child: Stack(
                    children: [
                      // Imagen de fondo del mapa (desde HTML)
                      Positioned.fill(
                        child: Image.network(
                          'https://lh3.googleusercontent.com/aida-public/AB6AXuAcxFzIrdgu8qBCKpvYEahx3m3vBfMHSyTINNMbZI_q2bQaJaVdZKc3a3W22jPlR8V88D24imZDLIcv4Y6nBTu5wN60k4IEp61bMPlYr16u8Ny8j6vpW2A5YmMAAkd1tGeLRIg6UfgKm4Pc_v-w2e1oRZP575QmelIc5FKialFxMcyraROJcCn1W2gJSY4rH_MAfyfPNso97XoS7CI6C1WabdB-XtKR8pUo2eMtojGF3Iw0aSZA3Gs',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            // Fallback con degradado si falla la imagen
                            return Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    const Color(0xFFE2E7FF),
                                    const Color(0xFFDAE2FD).withOpacity(0.7),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      // Anillos y radiales de Santa Cruz (CustomPainter)
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _AnillosPainter(),
                        ),
                      ),

                      // === HUD SUPERIOR: BÚSQUEDA Y FILTROS ===
                      Positioned(
                        top: 12,
                        left: 0,
                        right: 0,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            children: [
                              // Búsqueda blanca sólida
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(25),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF131B2E).withOpacity(0.08),
                                      blurRadius: 20,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                child: Row(
                                  children: [
                                    const Icon(Icons.search, color: Color(0xFF004520), size: 20),
                                    const SizedBox(width: 10),
                                    const Expanded(
                                      child: Text(
                                        'Av. San Martín & 3er Anillo',
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: Color(0xFF131B2E),
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: Color(0xFFEAEDFF),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: const Icon(Icons.tune, color: Color(0xFF404940), size: 16),
                                    ),
                                  ],
                                ),
                              ),
                              
                              const SizedBox(height: 8),

                              // Filtros chips
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    _buildFilterChip('Por hora', Icons.schedule, true),
                                    const SizedBox(width: 8),
                                    _buildFilterChip('Techado', Icons.roofing, false, const Color(0xFF006E2D)),
                                    const SizedBox(width: 8),
                                    _buildFilterChip('24/7', Icons.videocam, false, const Color(0xFF00348F)),
                                    const SizedBox(width: 8),
                                    _buildFilterChip('QR Simple', Icons.qr_code_2, false, const Color(0xFF004520)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // === BOTONES FLOTANTES DERECHA ===
                      Positioned(
                        right: 16,
                        top: 112,
                        child: Column(
                          children: [
                            _buildFloatingButton(Icons.my_location),
                            const SizedBox(height: 8),
                            _buildFloatingButton(Icons.layers),
                          ],
                        ),
                      ),

                      // === PINS INTERACTIVOS (CON GESTURE DETECTOR MEJORADO) ===
                      ..._buildMapPins(size),

                      // === MARCADOR UBICACIÓN CONDUCTOR ===
                      Positioned(
                        top: 220,
                        left: size.width * 0.45,
                        child: AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, child) {
                            return Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: 32 * (1 + _pulseController.value * 0.5),
                                  height: 32 * (1 + _pulseController.value * 0.5),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: const Color(0xFF00348F).withOpacity(0.3 * (1 - _pulseController.value)),
                                  ),
                                ),
                                Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: const Color(0xFF0048C1),
                                    border: Border.all(color: Colors.white, width: 2),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.2),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(Icons.navigation, size: 10, color: Colors.white),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // === BOTTOM SHEET FLOTANTE O GRID 2x2 ===
                _selectedPinIndex != null ? _buildBottomSheet() : _build4CardsGrid(),
              ],
            ),
          ),

          // === HEADER FIJO (como en el HTML) ===
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.only(top: safePadding.top),
              decoration: BoxDecoration(
                color: Colors.white, // Blanco sólido (no transparente)
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    // Logo + Nombre
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0D5F30),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.local_parking,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'ParkinGo',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF131B2E),
                                    letterSpacing: -0.1,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF7CF994),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    'SCZ',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF007230),
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Row(
                              children: [
                                Icon(Icons.near_me, size: 12, color: Color(0xFF004520)),
                                SizedBox(width: 2),
                                Text(
                                  'Santa Cruz de la Sierra',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF404940),
                                    letterSpacing: 0.05,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Spacer(),
                    // Avatar perfil
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.network(
                          'https://lh3.googleusercontent.com/aida/AEtjO1WFl9NzPh8PYhNymeSE-3meMC2xCxrMy4tEWxU5U4O4EhZffeIUlD6VbDDpE8ZWeTqBpja5Vw4PccmnyvEjq3Zn1DvH6TfmHbUcZQP1woTFdgLa03ccgTPZ7zoxeLYXba2gZtt1f4W_7byZVfB9Xy_q1p_mkaRbBwW-OXVYcHiHew7Cet36WbCXTZey0sZ7wXFI6ZozmuxrpHuMjY6aL7qWLcZVo0Ijuc9SvRbICZY67MDMBDn32HF0WuV-9CM73iopwKAi1VU',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: const Color(0xFF0D5F30),
                              child: const Icon(Icons.person, color: Colors.white),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // === WIDGETS AUXILIARES ===

  Widget _buildParqueoCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEAEDFF).withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (_selectedPinIndex == null || _selectedPinIndex == 0)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF7CF994),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'MÁS CERCANO',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF007230),
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        const SizedBox(width: 6),
                        const Icon(Icons.navigation, size: 13, color: Color(0xFF004520)),
                        const SizedBox(width: 2),
                        Text(
                          _parqueoActual['distancia'],
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF404940),
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _parqueoActual['nombre'],
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF131B2E),
                        height: 1.25,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _parqueoActual['disponibles'] > 0
                                ? const Color(0xFF006E2D)
                                : const Color(0xFFBA1A1A),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _parqueoActual['disponibles'] > 0
                              ? '${_parqueoActual['disponibles']} libres'
                              : 'Lleno',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _parqueoActual['disponibles'] > 0
                                ? const Color(0xFF006E2D)
                                : const Color(0xFFBA1A1A),
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Tiempo real',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF404940),
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.star, size: 16, color: Colors.amber[700]),
              const SizedBox(width: 4),
              Text(
                '${_parqueoActual['rating']}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF131B2E),
                  letterSpacing: 0.1,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '(${_parqueoActual['reviews']})',
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF404940),
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(width: 8),
              const Text('•', style: TextStyle(color: Color(0xFF707A6F))),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _parqueoActual['direccion'],
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF404940),
                    letterSpacing: 0.3,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _buildFeatureBadge(Icons.roofing, 'Techado', const Color(0xFF006E2D)),
              _buildFeatureBadge(Icons.security, 'Seguridad 24/7', const Color(0xFF004520)),
              _buildFeatureBadge(Icons.qr_code_scanner, 'Acceso QR Automático', const Color(0xFF00348F)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'TARIFA BASE',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF404940),
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        'Bs $_precioActual',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0D5F30),
                          letterSpacing: -0.6,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _unidadActual,
                        style: const TextStyle(
                          fontSize: 15,
                          color: Color(0xFF404940),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Fracción mín.',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF404940),
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _parqueoActual['fraccion'],
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF131B2E),
                      letterSpacing: 0.1,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVehiculoBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFEAEDFF).withOpacity(0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: const Color(0xFFDAE2FD),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.directions_car, size: 16, color: Color(0xFF004520)),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Suzuki Vitara · 4022-EKP',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF131B2E),
                    letterSpacing: 0.1,
                  ),
                ),
                Text(
                  'Pase activo para Garita Automatizada',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF404940),
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {},
            child: const Text(
              'Cambiar',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF004520),
                letterSpacing: 0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: const Color(0xFFEAEDFF),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(Icons.turn_right, color: Color(0xFF004520)),
            onPressed: () {},
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFF0D5F30),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0D5F30).withOpacity(0.3),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.flash_on, size: 20, color: Colors.white),
                  SizedBox(width: 8),
                  Text(
                    'Reservar Plaza Inmediata',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      letterSpacing: -0.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, IconData icon, bool isActive, [Color? iconColor]) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF0D5F30) : Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 15,
            color: isActive ? Colors.white : (iconColor ?? const Color(0xFF004520)),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isActive ? Colors.white : const Color(0xFF131B2E),
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingButton(IconData icon) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 8,
          ),
        ],
      ),
      child: Icon(icon, color: const Color(0xFF004520), size: 20),
    );
  }

  List<Widget> _buildMapPins(Size screenSize) {
    List<Widget> pins = [];
    
    for (int i = 0; i < _parqueos.length; i++) {
      final parqueo = _parqueos[i];
      final isSelected = _selectedPinIndex == i;
      final isActive = isSelected || (_selectedPinIndex == null && i == 0);
      final isFull = parqueo['disponibles'] == 0;
      
      pins.add(
        Positioned(
          top: parqueo['top'],
          left: parqueo.containsKey('left') ? screenSize.width * parqueo['left'] : null,
          right: parqueo.containsKey('right') ? screenSize.width * parqueo['right'] : null,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque, // IMPORTANTE: captura todos los taps
            onTap: () {
              print('Pin $i tapped'); // Debug
              setState(() {
                // Toggle: si ya está seleccionado, deseleccionar
                _selectedPinIndex = (_selectedPinIndex == i) ? null : i;
              });
            },
            child: Container(
              padding: const EdgeInsets.all(8), // Área táctil más grande
              child: Transform.translate(
                offset: const Offset(-50, 0),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isActive
                            ? const Color(0xFF0D5F30)
                            : (isFull ? Colors.white : Colors.white),
                        borderRadius: BorderRadius.circular(20),
                        border: isActive ? Border.all(color: Colors.white, width: 2) : null,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(isActive ? 0.2 : 0.1),
                            blurRadius: isActive ? 8 : 4,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Bs ${parqueo['precio_hora']}/hr',
                            style: TextStyle(
                              fontSize: isActive ? 13 : 12,
                              fontWeight: FontWeight.w700,
                              color: isActive
                                  ? Colors.white
                                  : (isFull ? const Color(0xFFBA1A1A) : const Color(0xFF131B2E)),
                              letterSpacing: 0.1,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Container(
                            width: isActive ? 8 : 6,
                            height: isActive ? 8 : 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isActive
                                  ? const Color(0xFF7CF994)
                                  : (isFull ? const Color(0xFFBA1A1A) : const Color(0xFF006E2D)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isActive
                            ? Colors.white.withOpacity(0.95)
                            : (isFull ? const Color(0xFFFFDAD6) : const Color(0xFFEAEDFF)),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          if (isActive)
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 4,
                            ),
                        ],
                      ),
                      child: Text(
                        isFull ? 'Lleno' : '${parqueo['disponibles']} libres',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                          color: isActive
                              ? const Color(0xFF006E2D)
                              : (isFull ? const Color(0xFF93000A) : const Color(0xFF404940)),
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Transform.rotate(
                      angle: math.pi / 4,
                      child: Container(
                        width: isActive ? 10 : 8,
                        height: isActive ? 10 : 8,
                        decoration: BoxDecoration(
                          color: isActive ? const Color(0xFF0D5F30) : Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    
    return pins;
  }

  Widget _buildModalidadButton(String modalidad, String label) {
    final isActive = _selectedModalidad == modalidad;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedModalidad = modalidad;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            color: isActive ? const Color(0xFF0D5F30) : const Color(0xFF404940),
            letterSpacing: 0.1,
          ),
        ),
      ),
    );
  }

  // === MÉTODO: BOTTOM SHEET (cuando hay pin seleccionado) ===
  Widget _buildBottomSheet() {
    return Transform.translate(
      offset: const Offset(0, -28),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF131B2E).withOpacity(0.12),
              blurRadius: 30,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF707A6F).withOpacity(0.6),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            const SizedBox(height: 12),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  // Segmented control modalidad
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F3FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(child: _buildModalidadButton('hora', 'Por Horas')),
                        Expanded(child: _buildModalidadButton('dia', 'Por Día')),
                        Expanded(child: _buildModalidadButton('mes', 'Mensualidad')),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Card del parqueo
                  _buildParqueoCard(),

                  const SizedBox(height: 16),

                  // Banner vehículo
                  _buildVehiculoBanner(),

                  const SizedBox(height: 16),

                  // Botones CTA
                  _buildActionButtons(),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // === MÉTODO: GRID 2x2 (cuando NO hay pin seleccionado) ===
  Widget _build4CardsGrid() {
    return Transform.translate(
      offset: const Offset(0, -28),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF131B2E).withOpacity(0.12),
              blurRadius: 30,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFF707A6F).withOpacity(0.6),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              const SizedBox(height: 24),

              // Grid 2x2
              Row(
                children: [
                  Expanded(
                    child: _buildActionCard(
                      icon: Icons.search,
                      title: 'Buscar',
                      subtitle: 'Parqueos cercanos',
                      color: const Color(0xFF004520),
                      onTap: () {
                        // TODO: Navegar a búsqueda avanzada
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildActionCard(
                      icon: Icons.receipt_long,
                      title: 'Mis Reservas',
                      subtitle: 'Ver historial',
                      color: const Color(0xFF006E2D),
                      badge: '2',
                      onTap: () {
                        // Navegar al tab Mis Reservas (índice 2)
                        final homePageState = context.findAncestorStateOfType<State>();
                        if (homePageState != null && homePageState.mounted) {
                          // Cambiar el índice del bottom nav a 2 (Mis Reservas)
                          (homePageState as dynamic).setState(() {
                            (homePageState as dynamic)._currentIndex = 2;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              Row(
                children: [
                  Expanded(
                    child: _buildActionCard(
                      icon: Icons.directions_car,
                      title: 'Vehículos',
                      subtitle: 'Gestionar placas',
                      color: const Color(0xFF004520),
                      onTap: () {
                        // TODO: Navegar a tab Vehículos
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildActionCard(
                      icon: Icons.headset_mic,
                      title: 'Soporte',
                      subtitle: 'Ayuda 24/7',
                      color: const Color(0xFF8B6914),
                      onTap: () {
                        // TODO: Abrir soporte/chat
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Banner descuento (10% primera reserva)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF006E2D), Color(0xFF004520)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF004520).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.local_offer, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '10% de descuento',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Reserva ahora y ahorra en tu primer parqueo',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.85),
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
                  ],
                ),
              ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // === MÉTODO: ACTION CARD INDIVIDUAL (Rediseñada) ===
  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    String? badge,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icono + Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(icon, color: color, size: 26),
                    ),
                    if (badge != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF4444),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF4444).withOpacity(0.3),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: Text(
                          badge,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                  ],
                ),
                
                const SizedBox(height: 14),
                
                // Título
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF131B2E),
                    letterSpacing: -0.1,
                  ),
                ),
                
                const SizedBox(height: 4),
                
                // Subtítulo
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: const Color(0xFF707A6F).withOpacity(0.85),
                    height: 1.3,
                  ),
                ),
                
                const SizedBox(height: 4),
                
                // Icono flecha
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Icon(
                      Icons.chevron_right,
                      size: 22,
                      color: const Color(0xFF707A6F).withOpacity(0.5),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureBadge(IconData icon, String label, Color iconColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: iconColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF131B2E),
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

// === CUSTOM PAINTER: ANILLOS DE SANTA CRUZ ===
class _AnillosPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFF004520).withOpacity(0.35);

    final center = Offset(size.width / 2, size.height * 0.52);

    // Anillo 1 (punteado)
    paint.strokeWidth = 2.5;
    _drawDashedCircle(canvas, center, 70, paint);

    // Anillo 2
    paint.strokeWidth = 2;
    canvas.drawCircle(center, 140, paint);

    // Anillo 3
    paint.strokeWidth = 1.5;
    canvas.drawCircle(center, 210, paint);

    // Radiales
    paint.strokeWidth = 2;
    paint.strokeCap = StrokeCap.round;
    canvas.drawLine(center, Offset(size.width * 0.15, size.height * 0.17), paint);
    canvas.drawLine(center, Offset(size.width * 0.85, size.height * 0.23), paint);
    paint.strokeWidth = 2.5;
    canvas.drawLine(center, Offset(size.width * 0.5, size.height * 0.94), paint);
    paint.strokeWidth = 1.5;
    canvas.drawLine(center, Offset(size.width * 0.075, size.height * 0.63), paint);
  }

  void _drawDashedCircle(Canvas canvas, Offset center, double radius, Paint paint) {
    const dashWidth = 4.0;
    const dashSpace = 3.0;
    double startAngle = 0;
    final sweepAngle = dashWidth / radius;

    while (startAngle < 2 * math.pi) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
      startAngle += sweepAngle + (dashSpace / radius);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
