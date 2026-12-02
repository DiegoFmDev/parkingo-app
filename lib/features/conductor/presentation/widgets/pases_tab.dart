import 'package:flutter/material.dart';
import './mis_reservas_tab.dart'; // Import del comprobante

/// 🎫 Tab: Pases y Reservas
/// 
/// **Funcionalidad:**
/// - Lista de reservas activas y próximas
/// - Al hacer click → navega a comprobante QR (MisReservasTab)
/// - Tabs: Activos / Próximos / Historial

class PasesTab extends StatefulWidget {
  const PasesTab({super.key});

  @override
  State<PasesTab> createState() => _PasesTabState();
}

class _PasesTabState extends State<PasesTab> {
  int _selectedTab = 0; // 0: Activos, 1: Próximos, 2: Historial

  @override
  Widget build(BuildContext context) {
    final safePadding = MediaQuery.of(context).padding;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FF),
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          children: [
            // Espaciado header
            SizedBox(height: safePadding.top + 20),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Mis Pases',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF131B2E),
                      letterSpacing: -0.5,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.filter_list, color: Color(0xFF004520)),
                    onPressed: () {
                      // TODO: Filtros
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Tabs segmented control
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F3FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(child: _buildTabButton('Activos', 0)),
                    Expanded(child: _buildTabButton('Próximos', 1)),
                    Expanded(child: _buildTabButton('Historial', 2)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Lista de pases
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: _selectedTab == 0
                    ? _buildActivosList()
                    : _selectedTab == 1
                        ? _buildProximosList()
                        : _buildHistorialList(),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(String label, int index) {
    final isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: isSelected ? Colors.white : Colors.transparent,
          boxShadow: isSelected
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
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? const Color(0xFF004520) : const Color(0xFF707A6F),
            letterSpacing: 0.1,
          ),
        ),
      ),
    );
  }

  List<Widget> _buildActivosList() {
    return [
      _buildActivePassCard(
        parqueo: 'Equipetrol Norte - Torre Empresarial',
        plaza: 'A-23',
        ingreso: '14:30',
        vencimiento: '18:30',
        tiempoRestante: '2h 15min',
        vehiculo: 'Suzuki Vitara · 4022-EKP',
      ),
    ];
  }

  List<Widget> _buildProximosList() {
    return [
      _buildUpcomingPassCard(
        parqueo: 'Ventura Mall - Estacionamiento Norte',
        plaza: 'B-45',
        inicio: 'Mañana 09:00',
        vehiculo: 'Toyota Corolla · 5188-ABC',
      ),
      const SizedBox(height: 12),
      _buildUpcomingPassCard(
        parqueo: 'Casco Viejo - Calle 24 de Septiembre',
        plaza: 'C-12',
        inicio: '22 Sep, 15:00',
        vehiculo: 'Suzuki Vitara · 4022-EKP',
      ),
    ];
  }

  List<Widget> _buildHistorialList() {
    return [
      Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Icon(
                Icons.history,
                size: 64,
                color: const Color(0xFF707A6F).withOpacity(0.3),
              ),
              const SizedBox(height: 16),
              Text(
                'Historial de Pases',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF131B2E).withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Próximamente disponible',
                style: TextStyle(
                  fontSize: 14,
                  color: const Color(0xFF707A6F).withOpacity(0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    ];
  }

  Widget _buildActivePassCard({
    required String parqueo,
    required String plaza,
    required String ingreso,
    required String vencimiento,
    required String tiempoRestante,
    required String vehiculo,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF006E2D), Color(0xFF004520)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF004520).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            // Navegar a comprobante (MisReservasTab como pantalla completa)
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const MisReservasTab(),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header con badge ACTIVO
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: const Color(0xFF7CF994),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF004520),
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Text(
                            'ACTIVO',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF004520),
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.qr_code_2, size: 28, color: Colors.white),
                  ],
                ),
                
                const SizedBox(height: 14),
                
                // Nombre parqueo
                Text(
                  parqueo,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.2,
                  ),
                ),
                
                const SizedBox(height: 6),
                
                // Plaza
                Row(
                  children: [
                    Icon(Icons.local_parking, size: 16, color: Colors.white.withOpacity(0.85)),
                    const SizedBox(width: 6),
                    Text(
                      'Plaza $plaza',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withOpacity(0.85),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 14),
                
                // Tiempos
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ingreso',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white.withOpacity(0.7),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              ingreso,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 30,
                        color: Colors.white.withOpacity(0.3),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Vence',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white.withOpacity(0.7),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              vencimiento,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 12),
                
                // Tiempo restante + Ver QR button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tiempo restante',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          tiempoRestante,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF7CF994),
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const MisReservasTab(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF004520),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Text(
                            'Ver QR',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward, size: 16),
                        ],
                      ),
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

  Widget _buildUpcomingPassCard({
    required String parqueo,
    required String plaza,
    required String inicio,
    required String vehiculo,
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
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            // Navegar a comprobante (MisReservasTab como pantalla completa)
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const MisReservasTab(),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Badge PRÓXIMO
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: const Color(0xFFEAEDFF),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF0048C1),
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Text(
                            'PRÓXIMO',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0048C1),
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.schedule,
                      size: 24,
                      color: const Color(0xFF707A6F).withOpacity(0.5),
                    ),
                  ],
                ),
                
                const SizedBox(height: 12),
                
                // Nombre parqueo
                Text(
                  parqueo,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF131B2E),
                    letterSpacing: -0.2,
                  ),
                ),
                
                const SizedBox(height: 6),
                
                // Plaza + Inicio
                Row(
                  children: [
                    Icon(
                      Icons.local_parking,
                      size: 16,
                      color: const Color(0xFF707A6F).withOpacity(0.7),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Plaza $plaza',
                      style: TextStyle(
                        fontSize: 14,
                        color: const Color(0xFF707A6F).withOpacity(0.9),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      Icons.access_time,
                      size: 16,
                      color: const Color(0xFF707A6F).withOpacity(0.7),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      inicio,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF131B2E).withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 8),
                
                // Vehículo
                Row(
                  children: [
                    Icon(
                      Icons.directions_car,
                      size: 16,
                      color: const Color(0xFF707A6F).withOpacity(0.7),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      vehiculo,
                      style: TextStyle(
                        fontSize: 13,
                        color: const Color(0xFF707A6F).withOpacity(0.8),
                      ),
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
}
