import 'package:flutter/material.dart';

/// 🚗 Pantalla: Registrar Vehículo
/// 
/// **Funcionalidad:**
/// - Formulario completo de registro vehículo (pantalla normal, NO modal)
/// - Header con botón close + badge Seguro
/// - Placa estilo boliviano con bandera rojo/amarillo/verde + BOL
/// - Grid 2x2 tipos vehículo
/// - Swatches 5 colores visuales
/// - Chips sugeridos marca/modelo
/// - Toggles iOS estilo con Switch
/// - Botón CTA fijo: "Guardar y Continuar Reserva"
/// - Basado en HTML design system compartido

class RegistrarVehiculoPage extends StatefulWidget {
  const RegistrarVehiculoPage({super.key});

  @override
  State<RegistrarVehiculoPage> createState() => _RegistrarVehiculoPageState();
}

class _RegistrarVehiculoPageState extends State<RegistrarVehiculoPage> {
  final TextEditingController _placaController = TextEditingController(text: '4022-EKP');
  final TextEditingController _modeloController = TextEditingController(text: 'Suzuki Grand Vitara');
  final TextEditingController _colorController = TextEditingController(text: 'Blanco');
  
  String _tipoVehiculo = 'suv';
  String _colorSeleccionado = 'Blanco';
  bool _esPrincipal = true;
  bool _lprAutomatico = true;

  @override
  void dispose() {
    _placaController.dispose();
    _modeloController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final safePadding = MediaQuery.of(context).padding;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FF),
      body: Column(
        children: [
          // Header fijo con badge Seguro
          Container(
            padding: EdgeInsets.only(
              top: safePadding.top + 8,
              left: 4,
              right: 16,
              bottom: 8,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF8FF).withOpacity(0.85),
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
                // Botón close
                Container(
                  width: 44,
                  height: 44,
                  margin: const EdgeInsets.only(left: 4),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close,
                      size: 24,
                      color: Color(0xFF131B2E),
                    ),
                  ),
                ),
                
                // Título
                const Expanded(
                  child: Text(
                    'Registro De Vehículo',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF131B2E),
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                
                // Badge Seguro
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAEDFF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(
                        Icons.verified_user,
                        size: 16,
                        color: Color(0xFF004520),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Seguro',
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
                
                const SizedBox(width: 8),
                
                // Avatar perfil
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF004520),
                          const Color(0xFF006E2D),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: const Center(
                      child: Text(
                        'CM',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Formulario scrollable
          Expanded(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Campo 1: Placa
                  _buildPlacaField(),
                  const SizedBox(height: 24),

                  // Campo 2: Tipo de vehículo
                  _buildTipoVehiculoField(),
                  const SizedBox(height: 24),

                  // Campo 3: Marca y modelo
                  _buildMarcaModeloField(),
                  const SizedBox(height: 24),

                  // Campo 4: Color
                  _buildColorField(),
                  const SizedBox(height: 24),

                  // Toggles
                  _buildToggles(),
                  
                  const SizedBox(height: 100), // Espacio para botón fijo
                ],
              ),
            ),
          ),

          // Botón CTA fijo en bottom
          Container(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 12,
              bottom: safePadding.bottom + 12,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF8FF).withOpacity(0.9),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 20,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Botón principal
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      // TODO: Guardar vehículo
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D5F30),
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shadowColor: const Color(0xFF0D5F30).withOpacity(0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Text(
                          'Guardar y Continuar Reserva',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.1,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward, size: 20),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                
                // Trust & Security Microcopy
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.verified,
                      size: 15,
                      color: Color(0xFF004520),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Datos protegidos y validados con el estándar de seguridad vial cruceño.',
                        style: TextStyle(
                          fontSize: 11,
                          color: const Color(0xFF707A6F).withOpacity(0.8),
                          height: 1.3,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlacaField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label + Badge LPR
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: const [
                Text(
                  'Placa de Control',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF131B2E),
                    letterSpacing: 0.1,
                  ),
                ),
                SizedBox(width: 4),
                Text(
                  '*',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFBA1A1A),
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF004520),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.photo_camera, size: 13, color: Color(0xFF7CF994)),
                  SizedBox(width: 4),
                  Text(
                    'LPR Compatible',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF7CF994),
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        
        // Placa gráfica estilo boliviano
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFF2F3FF),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFFFF),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                  spreadRadius: -1,
                ),
              ],
            ),
            child: Row(
              children: [
                // Bandera BOL + identificador país
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Bandera rojo/amarillo/verde
                      Container(
                        width: 20,
                        height: 14,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 2,
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Expanded(
                              child: Container(color: const Color(0xFFD52B1E)),
                            ),
                            Expanded(
                              child: Container(color: const Color(0xFFFCD116)),
                            ),
                            Expanded(
                              child: Container(color: const Color(0xFF007934)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'BOL',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF707A6F),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Input placa
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SANTA CRUZ',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF707A6F),
                          letterSpacing: 1.2,
                        ),
                      ),
                      TextField(
                        controller: _placaController,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF131B2E),
                          letterSpacing: 2,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          hintText: '3145-TNB',
                          hintStyle: TextStyle(
                            color: Color(0xFFBFC9BD),
                          ),
                        ),
                        textCapitalization: TextCapitalization.characters,
                        maxLength: 8,
                        buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
                      ),
                    ],
                  ),
                ),
                
                // Verificación check
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Color(0xFF7CF994),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    size: 18,
                    color: Color(0xFF005320),
                  ),
                ),
              ],
            ),
          ),
        ),
        
        const SizedBox(height: 8),
        
        // Info crítico
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info,
              size: 14,
              color: const Color(0xFF00348F),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Dato crítico: el operador de garita y el lector LPR validarán tu ingreso con esta placa.',
                style: TextStyle(
                  fontSize: 11,
                  color: const Color(0xFF404940),
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTipoVehiculoField() {
    final tipos = [
      {
        'id': 'suv',
        'icon': Icons.directions_car,
        'label': 'Vagoneta / SUV',
        'sub': 'Altura std. 2.10m'
      },
      {
        'id': 'sedan',
        'icon': Icons.commute,
        'label': 'Automóvil',
        'sub': 'Sedán / Hatchback'
      },
      {
        'id': 'pickup',
        'icon': Icons.local_shipping,
        'label': 'Camioneta 4x4',
        'sub': 'Plaza amplia'
      },
      {
        'id': 'moto',
        'icon': Icons.two_wheeler,
        'label': 'Motocicleta',
        'sub': 'Espacio dedicado'
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: const [
            Text(
              'Tipo de Vehículo',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF131B2E),
                letterSpacing: 0.1,
              ),
            ),
            SizedBox(width: 4),
            Text(
              '*',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFFBA1A1A),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        
        // Grid 2x2
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.4,
          ),
          itemCount: tipos.length,
          itemBuilder: (context, index) {
            final tipo = tipos[index];
            final isSelected = _tipoVehiculo == tipo['id'];
            
            return GestureDetector(
              onTap: () => setState(() => _tipoVehiculo = tipo['id'] as String),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF0D5F30)
                      : const Color(0xFFEAEDFF),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(0xFF0D5F30).withOpacity(0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFFFFFFF).withOpacity(0.2)
                            : const Color(0xFFFFFFFF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        tipo['icon'] as IconData,
                        size: 20,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF004520),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            tipo['label'] as String,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF131B2E),
                              height: 1.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tipo['sub'] as String,
                            style: TextStyle(
                              fontSize: 11,
                              color: isSelected
                                  ? const Color(0xFF8BD79C)
                                  : const Color(0xFF404940),
                              letterSpacing: 0.3,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        
        const SizedBox(height: 8),
        
        Text(
          'Importante para asignar alturas libres y tarifas diferenciadas en garaje.',
          style: TextStyle(
            fontSize: 11,
            color: const Color(0xFF404940),
          ),
        ),
      ],
    );
  }

  Widget _buildMarcaModeloField() {
    final sugeridos = ['Toyota RAV4', 'Suzuki Swift', 'Toyota Hilux', 'Nissan Kicks'];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: const [
            Text(
              'Marca y Modelo',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF131B2E),
                letterSpacing: 0.1,
              ),
            ),
            SizedBox(width: 4),
            Text(
              '*',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFFBA1A1A),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        
        // Input con icono
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFEAEDFF),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 4,
                offset: const Offset(0, 1),
                spreadRadius: -1,
              ),
            ],
          ),
          child: TextField(
            controller: _modeloController,
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFF131B2E),
            ),
            decoration: const InputDecoration(
              hintText: 'Ej. Toyota RAV4, Suzuki Swift, Nissan Patrol',
              hintStyle: TextStyle(
                color: Color(0xFF707A6F),
              ),
              suffixIcon: Icon(
                Icons.toys,
                color: Color(0xFF404940),
                size: 20,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ),
        
        const SizedBox(height: 8),
        
        // Quick Pick Suggestions
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Text(
                'Sugeridos:',
                style: TextStyle(
                  fontSize: 11,
                  color: const Color(0xFF404940),
                ),
              ),
              const SizedBox(width: 8),
              ...sugeridos.map((modelo) => Padding(
                padding: const EdgeInsets.only(right: 6),
                child: GestureDetector(
                  onTap: () => setState(() => _modeloController.text = modelo),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAEDFF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      modelo,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF131B2E),
                      ),
                    ),
                  ),
                ),
              )).toList(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildColorField() {
    final colores = [
      {'nombre': 'Blanco', 'hex': 0xFFFFFFFF, 'checkColor': 0xFF004520},
      {'nombre': 'Plateado', 'hex': 0xFF94A3B8, 'checkColor': 0xFFFFFFFF},
      {'nombre': 'Negro', 'hex': 0xFF1E293B, 'checkColor': 0xFFFFFFFF},
      {'nombre': 'Rojo', 'hex': 0xFFDC2626, 'checkColor': 0xFFFFFFFF},
      {'nombre': 'Azul', 'hex': 0xFF2563EB, 'checkColor': 0xFFFFFFFF},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: const [
            Text(
              'Color del Vehículo',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF131B2E),
                letterSpacing: 0.1,
              ),
            ),
            SizedBox(width: 4),
            Text(
              '*',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFFBA1A1A),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        
        Row(
          children: [
            // Swatches visuales
            ...colores.map((color) {
              final isSelected = _colorSeleccionado == color['nombre'];
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _colorSeleccionado = color['nombre'] as String;
                    _colorController.text = color['nombre'] as String;
                  });
                },
                child: Container(
                  width: 32,
                  height: 32,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: Color(color['hex'] as int),
                    shape: BoxShape.circle,
                    boxShadow: [
                      if (isSelected)
                        BoxShadow(
                          color: Color(color['hex'] as int).withOpacity(0.4),
                          blurRadius: 8,
                          spreadRadius: 2,
                        )
                      else
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                        ),
                    ],
                  ),
                  child: isSelected
                      ? Icon(
                          Icons.check,
                          size: 16,
                          color: Color(color['checkColor'] as int),
                        )
                      : null,
                ),
              );
            }).toList(),
            
            const SizedBox(width: 12),
            
            // Input texto complementario
            Expanded(
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAEDFF),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                      spreadRadius: -1,
                    ),
                  ],
                ),
                child: TextField(
                  controller: _colorController,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF131B2E),
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Color',
                    hintStyle: TextStyle(
                      color: Color(0xFF707A6F),
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 8),
        
        Text(
          'Permite al operador ubicar visualmente tu vehículo en caso de asistencia.',
          style: TextStyle(
            fontSize: 11,
            color: const Color(0xFF404940),
          ),
        ),
      ],
    );
  }

  Widget _buildToggles() {
    return Column(
      children: [
        // Toggle 1: Vehículo Principal
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF2F3FF),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 4,
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(
                          Icons.star,
                          size: 18,
                          color: Color(0xFF004520),
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Marcar como vehículo principal',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF131B2E),
                            letterSpacing: 0.1,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Selección automática para reservas rápidas en 1-tap.',
                      style: TextStyle(
                        fontSize: 11,
                        color: const Color(0xFF404940),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Transform.scale(
                scale: 0.85,
                child: Switch(
                  value: _esPrincipal,
                  onChanged: (value) => setState(() => _esPrincipal = value),
                  activeColor: const Color(0xFF0D5F30),
                  activeTrackColor: const Color(0xFF7CF994),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 12),
        
        // Toggle 2: LPR Apertura Automática
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF2F3FF),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 4,
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(
                          Icons.sensor_door,
                          size: 18,
                          color: Color(0xFF004520),
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Apertura automática LPR',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF131B2E),
                            letterSpacing: 0.1,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Levanta la barrera de garita sin necesidad de bajar la ventana.',
                      style: TextStyle(
                        fontSize: 11,
                        color: const Color(0xFF404940),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Transform.scale(
                scale: 0.85,
                child: Switch(
                  value: _lprAutomatico,
                  onChanged: (value) => setState(() => _lprAutomatico = value),
                  activeColor: const Color(0xFF0D5F30),
                  activeTrackColor: const Color(0xFF7CF994),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
