import 'package:flutter/material.dart';

/// 🚗 Tab: Mis Vehículos
/// 
/// **Funcionalidad:**
/// - Lista de vehículos registrados
/// - Agregar nuevo vehículo
/// - Editar/Eliminar vehículos
/// - Seleccionar vehículo por defecto
/// - Datos de facturación (NIT, Razón Social)
/// 
/// **TODO:**
/// - [ ] Lista de vehículos con fotos
/// - [ ] Modal agregar vehículo (foto, placa, marca, modelo, color)
/// - [ ] Formulario de facturación
/// - [ ] Edición de vehículos
/// - [ ] Selector de vehículo default

class VehiculosTab extends StatelessWidget {
  const VehiculosTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FF),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverAppBar(
              floating: true,
              backgroundColor: const Color(0xFFFAF8FF),
              elevation: 0,
              title: const Text(
                'Mis Vehículos',
                style: TextStyle(
                  fontSize: 28,
                  height: 1.21,
                  letterSpacing: -0.42,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF131B2E),
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(
                    Icons.add_circle,
                    color: Color(0xFF0D5F30),
                    size: 28,
                  ),
                  onPressed: () {
                    _showAddVehicleDialog(context);
                  },
                ),
              ],
            ),
            
            // Lista de vehículos
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildVehicleCard(
                    marca: 'Suzuki',
                    modelo: 'Vitara',
                    placa: '4022-EKP',
                    color: 'Azul Marino',
                    isDefault: true,
                  ),
                  const SizedBox(height: 12),
                  _buildVehicleCard(
                    marca: 'Toyota',
                    modelo: 'Corolla',
                    placa: '5188-ABC',
                    color: 'Blanco',
                    isDefault: false,
                  ),
                  const SizedBox(height: 24),
                  
                  // Sección de facturación
                  _buildFacturacionSection(),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleCard({
    required String marca,
    required String modelo,
    required String placa,
    required String color,
    required bool isDefault,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        border: isDefault
            ? Border.all(
                color: const Color(0xFF0D5F30),
                width: 2,
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            // TODO: Ver detalles del vehículo
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Ícono de vehículo
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: const Color(0xFF0D5F30).withOpacity(0.1),
                  ),
                  child: const Icon(
                    Icons.directions_car,
                    size: 32,
                    color: Color(0xFF0D5F30),
                  ),
                ),
                const SizedBox(width: 16),
                
                // Información del vehículo
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '$marca $modelo',
                            style: const TextStyle(
                              fontSize: 17,
                              height: 1.29,
                              letterSpacing: -0.085,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF131B2E),
                            ),
                          ),
                          if (isDefault) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(9999),
                                color: const Color(0xFF7CF994).withOpacity(0.3),
                              ),
                              child: const Text(
                                'PREDETERMINADO',
                                style: TextStyle(
                                  fontSize: 9,
                                  height: 1.4,
                                  letterSpacing: 0.27,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF005320),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Placa: $placa',
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.33,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0D5F30),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Color: $color',
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.38,
                          letterSpacing: 0.13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF404940),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Botón de opciones
                PopupMenuButton<String>(
                  icon: const Icon(
                    Icons.more_vert,
                    color: Color(0xFF707A6F),
                  ),
                  onSelected: (value) {
                    // TODO: Manejar acciones
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 20),
                          SizedBox(width: 12),
                          Text('Editar'),
                        ],
                      ),
                    ),
                    if (!isDefault)
                      const PopupMenuItem(
                        value: 'default',
                        child: Row(
                          children: [
                            Icon(Icons.check_circle, size: 20),
                            SizedBox(width: 12),
                            Text('Establecer como predeterminado'),
                          ],
                        ),
                      ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 20, color: Color(0xFFBA1A1A)),
                          SizedBox(width: 12),
                          Text(
                            'Eliminar',
                            style: TextStyle(color: Color(0xFFBA1A1A)),
                          ),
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

  Widget _buildFacturacionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Datos de Facturación',
          style: TextStyle(
            fontSize: 20,
            height: 1.25,
            letterSpacing: -0.2,
            fontWeight: FontWeight.w700,
            color: Color(0xFF131B2E),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFacturacionField(
                label: 'NIT',
                value: '123456789',
                icon: Icons.badge,
              ),
              const SizedBox(height: 16),
              _buildFacturacionField(
                label: 'Razón Social',
                value: 'Juan Pérez Rojas',
                icon: Icons.person,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    // TODO: Editar datos de facturación
                  },
                  icon: const Icon(Icons.edit),
                  label: const Text('Editar Datos de Facturación'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF0D5F30),
                    side: const BorderSide(color: Color(0xFF0D5F30)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFacturacionField({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: const Color(0xFF707A6F),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  height: 1.18,
                  letterSpacing: 0.33,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF404940),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.33,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF131B2E),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showAddVehicleDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Agregar Vehículo'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(
                  labelText: 'Marca',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.directions_car),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Modelo',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Placa (Ej: 4022-EKP)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.confirmation_number),
                ),
                textCapitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Color',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.palette),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Guardar vehículo
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0D5F30),
              foregroundColor: Colors.white,
            ),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}
