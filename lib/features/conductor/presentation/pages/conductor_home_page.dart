import 'package:flutter/material.dart';
import '../widgets/explorar_tab.dart';
import '../widgets/buscar_tab.dart';
import '../widgets/pases_tab.dart';
import '../widgets/soporte_tab.dart';
import '../widgets/perfil_tab.dart';

/// 📱 Pantalla: Home Conductor (Autenticado)
/// 
/// **Funcionalidad:**
/// - Bottom Navigation Bar con 5 pestañas:
///   1. Explorar: Mapa + búsqueda + filtros + parqueos cercanos
///   2. Buscar: Búsqueda avanzada con filtros
///   3. Pases: Reservas activas y próximas (al click → comprobante)
///   4. Soporte: Asistencia 24/7 WhatsApp/Llamada/FAQs
///   5. Perfil: Datos usuario, vehículos, pagos, historial
/// 
/// **Navegación:**
/// Auth Page → Conductor Home (post-login)
class ConductorHomePage extends StatefulWidget {
  const ConductorHomePage({super.key});

  @override
  State<ConductorHomePage> createState() => _ConductorHomePageState();
}

class _ConductorHomePageState extends State<ConductorHomePage> {
  int _currentIndex = 0;
  bool _isBottomNavVisible = true;

  final List<Widget> _tabs = const [
    ExplorarTab(),
    BuscarTab(),
    PasesTab(),
    SoporteTab(),
    PerfilTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NotificationListener<ScrollNotification>(
        onNotification: (scrollNotification) {
          // Ocultar bottom nav al hacer scroll hacia abajo
          if (scrollNotification is ScrollUpdateNotification) {
            if (scrollNotification.metrics.pixels > 50 && _isBottomNavVisible) {
              setState(() => _isBottomNavVisible = false);
            } else if (scrollNotification.metrics.pixels <= 50 && !_isBottomNavVisible) {
              setState(() => _isBottomNavVisible = true);
            }
          }
          return false;
        },
        child: IndexedStack(
          index: _currentIndex,
          children: _tabs,
        ),
      ),
      bottomNavigationBar: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        height: _isBottomNavVisible ? null : 0,
        child: _isBottomNavVisible
            ? Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.85),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withOpacity(0.06),
                      blurRadius: 12,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: SizedBox(
                    height: 64,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildNavItem(
                          index: 0,
                          icon: Icons.explore_outlined,
                          activeIcon: Icons.explore,
                          label: 'Explorar',
                        ),
                        _buildNavItem(
                          index: 1,
                          icon: Icons.search,
                          activeIcon: Icons.search,
                          label: 'Buscar',
                        ),
                        _buildNavItem(
                          index: 2,
                          icon: Icons.confirmation_number_outlined,
                          activeIcon: Icons.confirmation_number,
                          label: 'Pases',
                        ),
                        _buildNavItem(
                          index: 3,
                          icon: Icons.headset_mic_outlined,
                          activeIcon: Icons.headset_mic,
                          label: 'Soporte',
                        ),
                        _buildNavItem(
                          index: 4,
                          icon: Icons.person_outline,
                          activeIcon: Icons.person,
                          label: 'Perfil',
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    final isActive = _currentIndex == index;
    final color = isActive
        ? const Color(0xFF0D5F30) // primary-container
        : const Color(0xFF404940); // on-surface-variant

    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              size: 24,
              color: color,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                height: 1.18,
                letterSpacing: 0.33,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
