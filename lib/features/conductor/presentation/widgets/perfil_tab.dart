import 'package:flutter/material.dart';
import '../pages/mis_vehiculos_page.dart';

/// 👤 Tab: Perfil (Conductor)
/// 
/// **Funcionalidad:**
/// - Ver datos del usuario con card hero
/// - 4 accesos principales: Vehículos, Pagos, Historial, Notificaciones
/// - Cada opción abre pantalla completa
/// - Cerrar sesión

class PerfilTab extends StatefulWidget {
  const PerfilTab({super.key});

  @override
  State<PerfilTab> createState() => _PerfilTabState();
}

class _PerfilTabState extends State<PerfilTab> {
  @override
  Widget build(BuildContext context) {
    final safePadding = MediaQuery.of(context).padding;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FF),
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          children: [
            // Espaciado para header fijo
            SizedBox(height: safePadding.top + 16),

            // === PROFILE HERO CARD ===
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF131B2E).withOpacity(0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Avatar + Edit button
                    Row(
                      children: [
                        // Avatar con badge verificado
                        Stack(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFFEAEDFF),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.person,
                                size: 36,
                                color: Color(0xFF004520),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF006E2D),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2),
                                ),
                                child: const Icon(
                                  Icons.check,
                                  size: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(width: 16),
                        
                        // Info usuario
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Carlos Méndez',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF131B2E),
                                  letterSpacing: -0.3,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.phone_iphone,
                                    size: 15,
                                    color: const Color(0xFF006E2D).withOpacity(0.8),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '+591 7845-8821',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: const Color(0xFF707A6F).withOpacity(0.9),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              // Badge VIP
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF7CF994).withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.verified,
                                      size: 12,
                                      color: Color(0xFF006E2D),
                                    ),
                                    const SizedBox(width: 4),
                                    const Text(
                                      'Conductor VIP Cruceño',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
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
                        
                        // Botón editar
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAEDFF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            onPressed: () {
                              // TODO: Editar perfil
                            },
                            icon: const Icon(
                              Icons.edit,
                              size: 18,
                              color: Color(0xFF004520),
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Stats row (Billetera + Pases)
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F3FF),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          // Billetera
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.account_balance_wallet,
                                      size: 16,
                                      color: const Color(0xFF004520).withOpacity(0.7),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Billetera ParkinGo',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF707A6F).withOpacity(0.9),
                                        letterSpacing: 0.1,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                RichText(
                                  text: const TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'Bs 45',
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF004520),
                                          letterSpacing: -0.5,
                                        ),
                                      ),
                                      TextSpan(
                                        text: '.00',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF707A6F),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ElevatedButton(
                                  onPressed: () {
                                    // TODO: Recargar QR
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF004520),
                                    foregroundColor: Colors.white,
                                    minimumSize: const Size(double.infinity, 32),
                                    padding: EdgeInsets.zero,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: const [
                                      Icon(Icons.qr_code_2, size: 16),
                                      SizedBox(width: 6),
                                      Text(
                                        'Recargar QR',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.1,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(width: 14),
                          
                          // Divider
                          Container(
                            width: 1,
                            height: 80,
                            color: const Color(0xFFBFC9BD).withOpacity(0.3),
                          ),
                          
                          const SizedBox(width: 14),
                          
                          // Pases usados
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFAF8FF), // Mismo color del fondo general
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.03),
                                    blurRadius: 6,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.history_toggle_off,
                                        size: 16,
                                        color: const Color(0xFF0048C1).withOpacity(0.7),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Pases Usados',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF707A6F).withOpacity(0.9),
                                          letterSpacing: 0.1,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  RichText(
                                    text: const TextSpan(
                                      children: [
                                        TextSpan(
                                          text: '24',
                                          style: TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF131B2E),
                                            letterSpacing: -0.5,
                                          ),
                                        ),
                                        TextSpan(
                                          text: ' reservas',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0xFF707A6F),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.shield,
                                        size: 14,
                                        color: Color(0xFF006E2D),
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          'Acceso Rápido 1º-4º',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF006E2D).withOpacity(0.9),
                                            letterSpacing: 0.1,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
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

            const SizedBox(height: 24),

            // === 4 BOTONES PRINCIPALES ===
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _buildMainMenuItem(
                    icon: Icons.directions_car,
                    title: 'Mis Vehículos',
                    subtitle: '2 vehículos registrados · LPR activo',
                    color: const Color(0xFF004520),
                    onTap: () {
                      // Navegar a pantalla de mis vehículos
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const MisVehiculosPage(),
                        ),
                      );
                    },
                  ),
                  
                  const SizedBox(height: 12),
                  
                  _buildMainMenuItem(
                    icon: Icons.credit_card,
                    title: 'Métodos de Pago',
                    subtitle: 'QR Simple · Billetera · Facturación',
                    color: const Color(0xFF006E2D),
                    onTap: () {
                      // TODO: Navegar a pantalla pagos
                    },
                  ),
                  
                  const SizedBox(height: 12),
                  
                  _buildMainMenuItem(
                    icon: Icons.history,
                    title: 'Historial Completo',
                    subtitle: 'Reservas, transacciones y recibos',
                    color: const Color(0xFF0048C1),
                    onTap: () {
                      // TODO: Navegar a pantalla historial
                    },
                  ),
                  
                  const SizedBox(height: 12),
                  
                  _buildMainMenuItem(
                    icon: Icons.notifications_active,
                    title: 'Notificaciones',
                    subtitle: 'Avisos de vencimiento y alertas',
                    color: const Color(0xFF8B6914),
                    onTap: () {
                      // TODO: Navegar a pantalla notificaciones
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // === BOTÓN CERRAR SESIÓN ===
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        // TODO: Logout
                        Navigator.of(context).pushReplacementNamed('/auth');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFDAD6),
                        foregroundColor: const Color(0xFF93000A),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.logout, size: 18),
                          SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              'Cerrar Sesión',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.1,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  Text(
                    'ParkinGo Santa Cruz · v2.4.1 · Hecho con orgullo cruceño',
                    style: TextStyle(
                      fontSize: 11,
                      color: const Color(0xFF707A6F).withOpacity(0.6),
                      letterSpacing: 0.2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildMainMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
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
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 26,
                  ),
                ),
                
                const SizedBox(width: 14),
                
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF131B2E),
                          letterSpacing: -0.1,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: const Color(0xFF707A6F).withOpacity(0.85),
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                
                Icon(
                  Icons.chevron_right,
                  color: const Color(0xFF707A6F).withOpacity(0.5),
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
