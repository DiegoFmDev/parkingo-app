import 'package:flutter/material.dart';
import '../pages/detalle_parqueo_page.dart';

/// 🔍 Tab: Buscar Parqueos (Conductor)
/// 
/// **Funcionalidad:**
/// - Búsqueda por zona/anillo/garaje
/// - Filtros horizontales con chips
/// - Toggle Lista/Mapa
/// - Cards de resultados con disponibilidad en vivo
/// - Modal de filtros avanzados
/// - Click en card → Navega a DetalleParqueoPage

class BuscarTab extends StatefulWidget {
  const BuscarTab({super.key});

  @override
  State<BuscarTab> createState() => _BuscarTabState();
}

class _BuscarTabState extends State<BuscarTab> {
  final TextEditingController _searchController = TextEditingController(text: 'Equipetrol');
  bool _vistaLista = true;
  bool _filtroTechado = true;
  bool _mostrarModalFiltros = false;

  final List<Map<String, dynamic>> _resultados = [
    {
      'nombre': 'Torre Empresarial Dúo',
      'rating': 4.9,
      'distancia': '450 m',
      'horario': '06:30 - 23:30',
      'precioHora': 8,
      'precioDia': 45,
      'disponibles': 14,
      'tipoIot': 'IoT',
      'fotos': 3,
    },
    {
      'nombre': 'Garaje Los Tajibos Business',
      'rating': 5.0,
      'distancia': '850 m',
      'horario': '24 Horas',
      'precioHora': 12,
      'precioDia': 70,
      'disponibles': 8,
      'tipoIot': 'Valet',
      'fotos': 5,
    },
    {
      'nombre': 'Estacionamiento Sirari Norte',
      'rating': 4.7,
      'distancia': '1.2 km',
      'horario': '07:00 - 22:00',
      'precioHora': 7,
      'precioDia': 40,
      'disponibles': 5,
      'tipoIot': null,
      'fotos': 0,
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final safePadding = MediaQuery.of(context).padding;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FF),
      body: Stack(
        children: [
          // Contenido principal
          Column(
            children: [
              // Header con logo y búsqueda
              Container(
                padding: EdgeInsets.only(
                  top: safePadding.top + 8,
                  left: 16,
                  right: 16,
                  bottom: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF8FF).withOpacity(0.8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Row logo + notificaciones
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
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
                                    color: const Color(0xFF0D5F30).withOpacity(0.3),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              child: const Icon(Icons.local_parking, color: Colors.white, size: 20),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Text(
                                      'ParkinGo',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF004520),
                                        letterSpacing: -0.2,
                                        height: 1.0,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF7CF994).withOpacity(0.4),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text(
                                        'SCZ',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF006E2D),
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  'Buscar',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: const Color(0xFF707A6F).withOpacity(0.9),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.notifications_outlined, color: Color(0xFF004520)),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Barra de búsqueda
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F3FF),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        style: const TextStyle(
                          fontSize: 15,
                          color: Color(0xFF131B2E),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Buscar zona, anillo o garaje...',
                          hintStyle: TextStyle(
                            color: const Color(0xFF707A6F).withOpacity(0.6),
                          ),
                          prefixIcon: const Icon(Icons.search, color: Color(0xFF004520), size: 22),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFDAE2FD),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close, size: 16, color: Color(0xFF707A6F)),
                                  ),
                                  onPressed: () => setState(() => _searchController.clear()),
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Chips de filtros horizontales
              Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildFilterChip(
                      label: 'Techado',
                      icon: Icons.check_circle,
                      isSelected: _filtroTechado,
                      onTap: () => setState(() => _filtroTechado = !_filtroTechado),
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      label: 'Máx Bs 10/h',
                      icon: Icons.payments,
                      isSelected: false,
                      onTap: () {},
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      label: 'Abierto ahora',
                      icon: Icons.circle,
                      isSelected: false,
                      showPulse: true,
                      onTap: () {},
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChipPrimary(
                      label: 'Filtros (3)',
                      icon: Icons.tune,
                      onTap: () => setState(() => _mostrarModalFiltros = true),
                    ),
                  ],
                ),
              ),

              // Contador resultados + toggle vista
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '3 resultados',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF131B2E),
                          ),
                        ),
                        Text(
                          '• Equipetrol Norte',
                          style: TextStyle(
                            fontSize: 11,
                            color: const Color(0xFF707A6F).withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F3FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          _buildViewButton('Lista', Icons.format_list_bulleted, _vistaLista, () {
                            setState(() => _vistaLista = true);
                          }),
                          _buildViewButton('Mapa', Icons.map, !_vistaLista, () {
                            setState(() => _vistaLista = false);
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Lista de resultados
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: _resultados.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    if (index == _resultados.length) {
                      return _buildLoadMoreButton();
                    }
                    return _buildResultCard(_resultados[index]);
                  },
                ),
              ),
            ],
          ),

          // Modal de filtros
          if (_mostrarModalFiltros) _buildModalFiltros(),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    bool showPulse = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF7CF994) : const Color(0xFFEAEDFF),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 4,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showPulse)
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFF006E2D),
                  shape: BoxShape.circle,
                ),
              )
            else if (isSelected)
              Icon(
                icon,
                size: 16,
                color: const Color(0xFF004520),
              )
            else
              Icon(
                icon,
                size: 16,
                color: const Color(0xFF004520),
              ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? const Color(0xFF004520) : const Color(0xFF131B2E),
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChipPrimary({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF004520),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF004520).withOpacity(0.3),
              blurRadius: 8,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: Colors.white),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildViewButton(String label, IconData icon, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? const Color(0xFF004520) : const Color(0xFF707A6F),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? const Color(0xFF004520) : const Color(0xFF707A6F),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(Map<String, dynamic> data) {
    final es24Horas = data['horario'] == '24 Horas';
    
    return GestureDetector(
      onTap: () {
        // Navegar a detalle del parqueo
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => DetalleParqueoPage(
              parqueoId: data['nombre'].toString().toLowerCase().replaceAll(' ', '-'),
              parqueoNombre: data['nombre'],
              zonaNombre: 'Zona Centro',
              plazasDisponibles: data['disponibles'] ?? 0,
              tarifaBase: (data['precioHora'] ?? 7).toDouble(),
              distancia: double.tryParse(data['distancia'].toString().replaceAll(' m', '').replaceAll(' km', '')) ?? 0.5,
            ),
          ),
        );
      },
      child: Container(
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
        child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Título + rating + precio
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  data['nombre'],
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF131B2E),
                                    letterSpacing: -0.1,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEAEDFF),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.star, size: 13, color: Color(0xFF006E2D)),
                                    const SizedBox(width: 3),
                                    Text(
                                      data['rating'].toString(),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF004520),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          
                          // Distancia + horario
                          Row(
                            children: [
                              Icon(Icons.near_me, size: 14, color: const Color(0xFF707A6F).withOpacity(0.7)),
                              const SizedBox(width: 4),
                              Text(
                                data['distancia'],
                                style: TextStyle(
                                  fontSize: 13,
                                  color: const Color(0xFF707A6F).withOpacity(0.9),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text('•', style: TextStyle(color: const Color(0xFF707A6F).withOpacity(0.5))),
                              const SizedBox(width: 8),
                              Icon(
                                es24Horas ? Icons.all_inclusive : Icons.schedule,
                                size: 14,
                                color: es24Horas ? const Color(0xFF006E2D) : const Color(0xFF707A6F).withOpacity(0.7),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                data['horario'],
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: es24Horas ? FontWeight.w600 : FontWeight.w400,
                                  color: es24Horas ? const Color(0xFF006E2D) : const Color(0xFF707A6F).withOpacity(0.9),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(width: 12),
                    
                    // Precio
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'Bs ${data['precioHora']}',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF004520),
                                  letterSpacing: -0.5,
                                ),
                              ),
                              TextSpan(
                                text: '/h',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFF707A6F).withOpacity(0.9),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          'Bs ${data['precioDia']} día',
                          style: TextStyle(
                            fontSize: 11,
                            color: const Color(0xFF707A6F).withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Strip disponibilidad + botones
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F3FF).withOpacity(0.7),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: const Color(0xFF006E2D),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF006E2D).withOpacity(0.5),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${data['disponibles']} libres',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF006E2D),
                      ),
                    ),
                    if (data['tipoIot'] != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDAE2FD),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          data['tipoIot'],
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF707A6F),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                
                Row(
                  children: [
                    if (data['fotos'] > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAEDFF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.photo_library, size: 15, color: Color(0xFF004520)),
                            const SizedBox(width: 4),
                            Text(
                              'Fotos (${data['fotos']})',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF131B2E),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF004520),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF004520).withOpacity(0.3),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: const Text(
                        'Reservar',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildLoadMoreButton() {
    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 16),
      child: ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFEAEDFF),
          foregroundColor: const Color(0xFF004520),
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.expand_circle_down, size: 20),
            SizedBox(width: 8),
            Text(
              'Mostrar más parqueos (+18 disponibles)',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModalFiltros() {
    return GestureDetector(
      onTap: () => setState(() => _mostrarModalFiltros = false),
      child: Container(
        color: const Color(0xFF131B2E).withOpacity(0.4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            GestureDetector(
              onTap: () {}, // Prevenir cierre al tocar modal
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Drag handle
                    Container(
                      width: 48,
                      height: 6,
                      decoration: BoxDecoration(
                        color: const Color(0xFFDAE2FD),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Filtros de Búsqueda',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF131B2E),
                              ),
                            ),
                            Text(
                              'Zona Equipetrol, Santa Cruz',
                              style: TextStyle(
                                fontSize: 11,
                                color: const Color(0xFF707A6F).withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () => setState(() => _mostrarModalFiltros = false),
                          icon: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAEDFF),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close, size: 18, color: Color(0xFF004520)),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Contenido filtros
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Tipo de Infraestructura',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF131B2E),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // Opciones placeholder
                    Text(
                      'Filtros avanzados próximamente disponibles',
                      style: TextStyle(
                        fontSize: 14,
                        color: const Color(0xFF707A6F).withOpacity(0.8),
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Botones acción
                    Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFEAEDFF),
                              foregroundColor: const Color(0xFF004520),
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Restablecer',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: () => setState(() => _mostrarModalFiltros = false),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF004520),
                              foregroundColor: Colors.white,
                              elevation: 2,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Aplicar Filtros (3)',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    SizedBox(height: MediaQuery.of(context).padding.bottom + 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
