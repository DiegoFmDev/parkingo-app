import 'package:flutter/material.dart';
import 'registrar_vehiculo_page.dart';
import 'pago_qr_page.dart';

class DetalleParqueoPage extends StatefulWidget {
  final String parqueoId;
  final String parqueoNombre;
  final String? zonaNombre;
  final int plazasDisponibles;
  final double tarifaBase;
  final double distancia;

  const DetalleParqueoPage({
    super.key,
    required this.parqueoId,
    required this.parqueoNombre,
    this.zonaNombre,
    required this.plazasDisponibles,
    required this.tarifaBase,
    required this.distancia,
  });

  @override
  State<DetalleParqueoPage> createState() => _DetalleParqueoPageState();
}

class _DetalleParqueoPageState extends State<DetalleParqueoPage> {
  String _diaSeleccionado = 'hoy';
  String _metodoSeleccionado = 'qr';
  String? _plazaSeleccionada;
  int _horasSeleccionadas = 3;
  int _pisoSeleccionado = 0;
  int? _vehiculoSeleccionadoIndex;

  TimeOfDay _horaEntrada = const TimeOfDay(hour: 14, minute: 0);

  final List<Map<String, String>> _vehiculosRegistrados = [
    {
      'marca': 'Toyota',
      'modelo': 'Hilux',
      'color': 'Blanco',
      'placa': '4821-LKS',
      'tipo': 'Camioneta 4x4',
    },
    {
      'marca': 'Nissan',
      'modelo': 'Sentra',
      'color': 'Gris',
      'placa': '3107-PBM',
      'tipo': 'Sedán',
    },
  ];

  final List<Map<String, dynamic>> _pisos = [
    {
      'label': 'PB',
      'nombre': 'Planta Baja',
      'plazas': {
        'A-01': 'ocupado',
        'A-02': 'disponible',
        'A-03': 'reservado',
        'A-04': 'disponible',
        'A-05': 'disponible',
        'A-06': 'ocupado',
        'B-01': 'disponible',
        'B-02': 'ocupado',
        'B-03': 'disponible',
        'B-04': 'reservado',
        'B-05': 'disponible',
        'B-06': 'disponible',
      },
    },
    {
      'label': 'P1',
      'nombre': 'Primer Piso',
      'plazas': {
        'C-01': 'disponible',
        'C-02': 'disponible',
        'C-03': 'disponible',
        'C-04': 'ocupado',
        'D-01': 'reservado',
        'D-02': 'disponible',
        'D-03': 'ocupado',
        'D-04': 'disponible',
      },
    },
    {
      'label': 'P2',
      'nombre': 'Segundo Piso',
      'plazas': {
        'E-01': 'disponible',
        'E-02': 'disponible',
        'E-03': 'disponible',
        'E-04': 'disponible',
        'E-05': 'ocupado',
        'E-06': 'reservado',
      },
    },
  ];

  @override
  void initState() {
    super.initState();
    // Inicializar el primer vehículo como seleccionado por defecto
    if (_vehiculosRegistrados.isNotEmpty) {
      _vehiculoSeleccionadoIndex = 0;
    }
  }

  String _calcularHoraSalida() {
    final minutos = (_horaEntrada.minute + (_horasSeleccionadas * 60));
    final horas = _horaEntrada.hour + (minutos ~/ 60);
    final minutosFinales = minutos % 60;
    return '${(horas % 24).toString().padLeft(2, '0')}:${minutosFinales.toString().padLeft(2, '0')}';
  }

  Future<void> _seleccionarHoraEntrada() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _horaEntrada,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            timePickerTheme: TimePickerThemeData(
              backgroundColor: Colors.white,
              hourMinuteShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              dayPeriodBorderSide: const BorderSide(color: Color(0xFF0D5F30)),
              dayPeriodShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _horaEntrada) {
      setState(() => _horaEntrada = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final safePadding = MediaQuery.of(context).padding;
    final espaciosLibres = _pisos
        .expand((p) => (p['plazas'] as Map).values)
        .where((e) => e == 'disponible')
        .length;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FF),
      body: Column(
        children: [
          _buildHeader(safePadding),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  _buildHeroCard(espaciosLibres),
                  const SizedBox(height: 20),
                  _buildCroquisPlazas(),
                  const SizedBox(height: 24),
                  _buildDiaSelector(),
                  const SizedBox(height: 24),
                  _buildVehiculoSelector(),
                  const SizedBox(height: 24),
                  _buildHoraYDuracion(),
                  const SizedBox(height: 24),
                  _buildDetalleCotizacion(),
                  const SizedBox(height: 24),
                  _buildMetodosPago(),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
          _buildCTAButton(),
        ],
      ),
    );
  }

  Widget _buildHeader(EdgeInsets safePadding) {
    return Container(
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
          Expanded(
            child: Text(
              widget.parqueoNombre,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Color(0xFF131B2E),
                letterSpacing: -0.1,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Icon(Icons.favorite_border, size: 22, color: Color(0xFF707A6F)),
        ],
      ),
    );
  }

  Widget _buildHeroCard(int espaciosLibres) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF0D5F30),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0D5F30).withOpacity(0.2),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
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
                      Text(
                        widget.zonaNombre ?? 'Zona Centro',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF7CF994),
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.parqueoNombre,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.verified,
                          size: 15, color: Color(0xFF0D5F30)),
                      const SizedBox(width: 4),
                      Text(
                        '$espaciosLibres libres',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0D5F30),
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildQuickFeature(Icons.security, 'Cámaras 24/7'),
                const SizedBox(width: 10),
                _buildQuickFeature(Icons.qr_code_2, 'QR Simple'),
                const SizedBox(width: 10),
                _buildQuickFeature(Icons.roofing, 'Techado'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickFeature(IconData icon, String text) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: const Color(0xFF7CF994)),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.white,
                  letterSpacing: 0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCroquisPlazas() {
    final plazasPiso = Map<String, String>.from(
      _pisos[_pisoSeleccionado]['plazas'] as Map,
    );
    final libresEnPiso =
        plazasPiso.values.where((e) => e == 'disponible').length;
    final totalEnPiso = plazasPiso.length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Selecciona tu Plaza',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF131B2E),
                    letterSpacing: 0.1,
                  ),
                ),
                if (_plazaSeleccionada != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7CF994),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Plaza $_plazaSeleccionada',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF004520),
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          if (_pisos.length > 1) ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_pisos.length, (i) {
                  final piso = _pisos[i];
                  final libres = (piso['plazas'] as Map)
                      .values
                      .where((v) => v == 'disponible')
                      .length;
                  final isSelected = i == _pisoSeleccionado;
                  return GestureDetector(
                    onTap: () => setState(() {
                      _pisoSeleccionado = i;
                      _plazaSeleccionada = null;
                    }),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF0D5F30)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF0D5F30)
                              : const Color(0xFFBFC9BD),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            piso['label'] as String,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF131B2E),
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$libres lib.',
                            style: TextStyle(
                              fontSize: 10,
                              color: isSelected
                                  ? const Color(0xFF7CF994)
                                  : const Color(0xFF404940),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 10),
          ],

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F3FF),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.layers, size: 14, color: Color(0xFF404940)),
                    const SizedBox(width: 6),
                    Text(
                      _pisos[_pisoSeleccionado]['nombre'] as String,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF404940),
                        letterSpacing: 0.2,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$libresEnPiso de $totalEnPiso libres',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF006E2D),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 1.4,
                  ),
                  itemCount: plazasPiso.length,
                  itemBuilder: (context, index) {
                    final entry = plazasPiso.entries.elementAt(index);
                    final codigo = entry.key;
                    final estado = entry.value;
                    final isSelected = _plazaSeleccionada == codigo;

                    Color bgColor;
                    Color textColor;
                    Color borderColor;
                    bool isClickable;
                    IconData? statusIcon;

                    switch (estado) {
                      case 'disponible':
                        bgColor = isSelected
                            ? const Color(0xFF006E2D)
                            : const Color(0xFFDDF5E7);
                        textColor = isSelected
                            ? Colors.white
                            : const Color(0xFF004520);
                        borderColor = isSelected
                            ? Colors.white
                            : const Color(0xFF7CF994);
                        isClickable = true;
                        statusIcon = null;
                        break;
                      case 'ocupado':
                        bgColor = const Color(0xFFFFDAD6);
                        textColor = const Color(0xFF93000A);
                        borderColor = const Color(0xFFFFB4AB);
                        isClickable = false;
                        statusIcon = Icons.lock;
                        break;
                      case 'reservado':
                        bgColor = const Color(0xFFFFF3CD);
                        textColor = const Color(0xFF5C4A00);
                        borderColor = const Color(0xFFFCD116);
                        isClickable = false;
                        statusIcon = Icons.schedule;
                        break;
                      default:
                        bgColor = const Color(0xFFBFC9BD);
                        textColor = const Color(0xFF404940);
                        borderColor = const Color(0xFFBFC9BD);
                        isClickable = false;
                        statusIcon = null;
                    }

                    return GestureDetector(
                      onTap: isClickable
                          ? () => setState(() {
                                _plazaSeleccionada = isSelected ? null : codigo;
                              })
                          : null,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: borderColor,
                            width: isSelected ? 2 : 1,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF006E2D)
                                        .withOpacity(0.3),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (statusIcon != null) ...[
                              Icon(statusIcon,
                                  size: 11, color: textColor.withOpacity(0.7)),
                              const SizedBox(height: 2),
                            ],
                            Text(
                              codigo,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: textColor,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 14),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildLeyendaItem('Libre', const Color(0xFFDDF5E7),
                        const Color(0xFF7CF994)),
                    _buildLeyendaItem('Ocupado', const Color(0xFFFFDAD6),
                        const Color(0xFFFFB4AB)),
                    _buildLeyendaItem('Reservado', const Color(0xFFFFF3CD),
                        const Color(0xFFFCD116)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeyendaItem(String label, Color bg, Color border) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: border, width: 1),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Color(0xFF404940),
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }

  Widget _buildDiaSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 10),
            child: Text(
              'Selecciona el Día',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF131B2E),
                letterSpacing: 0.1,
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _buildDiaOption('hoy', 'Hoy', 'Lun, 12 Dic', true),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildDiaOption('manana', 'Mañana', 'Mar, 13 Dic', false),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDiaOption(String id, String label, String fecha, bool enabled) {
    final isSelected = _diaSeleccionado == id;
    return GestureDetector(
      onTap: enabled ? () => setState(() => _diaSeleccionado = id) : null,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : const Color(0xFFF2F3FF),
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? Border.all(color: const Color(0xFF0D5F30), width: 2)
              : null,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF0D5F30).withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: isSelected ? const Color(0xFF0D5F30) : const Color(0xFF131B2E),
                letterSpacing: -0.1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              fecha,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF707A6F),
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehiculoSelector() {
    final tieneVehiculos = _vehiculosRegistrados.isNotEmpty;
    final vehiculoPrincipal = tieneVehiculos && _vehiculoSeleccionadoIndex != null
        ? _vehiculosRegistrados[_vehiculoSeleccionadoIndex!]
        : null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Row(
              children: const [
                Text(
                  'Vehículo Asignado',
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
          ),

          if (tieneVehiculos && vehiculoPrincipal != null) ...[
            // Card del vehículo principal con switch
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFF0D5F30),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0D5F30).withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D5F30).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.directions_car,
                      size: 24,
                      color: Color(0xFF0D5F30),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${vehiculoPrincipal['marca']} ${vehiculoPrincipal['modelo']} · ${vehiculoPrincipal['color']}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF131B2E),
                            letterSpacing: -0.1,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0D5F30).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                vehiculoPrincipal['placa']!,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0D5F30),
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              vehiculoPrincipal['tipo']!,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF707A6F),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Botón switch para cambiar vehículo
                  GestureDetector(
                    onTap: () => _mostrarMenuVehiculos(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F3FF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.swap_horiz,
                        size: 22,
                        color: Color(0xFF0D5F30),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            // Sin vehículos: mostrar aviso + botón para registrar
            GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const RegistrarVehiculoPage(),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFDAD6),
                  borderRadius: BorderRadius.circular(16),
                  border:
                      Border.all(color: const Color(0xFFBA1A1A), width: 1),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFBA1A1A).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.directions_car_outlined,
                        size: 26,
                        color: Color(0xFFBA1A1A),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Sin vehículo registrado',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF93000A),
                              letterSpacing: -0.1,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Toca aquí para agregar un vehículo',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF93000A),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward,
                        size: 20, color: Color(0xFF93000A)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Método para mostrar el menú de selección de vehículos
  Future<void> _mostrarMenuVehiculos(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle visual
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFBFC9BD),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Selecciona un Vehículo',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF131B2E),
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 16),
            // Lista de vehículos
            ...List.generate(_vehiculosRegistrados.length, (i) {
              final v = _vehiculosRegistrados[i];
              final isSelected = _vehiculoSeleccionadoIndex == i;
              return GestureDetector(
                onTap: () {
                  setState(() => _vehiculoSeleccionadoIndex = i);
                  Navigator.of(context).pop();
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFF2F3FF) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF0D5F30)
                          : const Color(0xFFE2E7FF),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF0D5F30).withOpacity(0.1)
                              : const Color(0xFFEAEDFF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.directions_car,
                          size: 22,
                          color: isSelected
                              ? const Color(0xFF0D5F30)
                              : const Color(0xFF404940),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${v['marca']} ${v['modelo']} · ${v['color']}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF131B2E),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              v['placa']!,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF707A6F),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isSelected)
                        const Icon(Icons.check_circle,
                            size: 22, color: Color(0xFF0D5F30)),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 10),
            // Botón para registrar otro vehículo
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const RegistrarVehiculoPage(),
                    ),
                  );
                },
                icon: const Icon(Icons.add_circle_outline,
                    size: 20, color: Color(0xFF0D5F30)),
                label: const Text(
                  'Registrar otro vehículo',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0D5F30),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: Color(0xFF0D5F30), width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            SizedBox(height: MediaQuery.of(context).padding.bottom + 10),
          ],
        ),
      ),
    );
  }

  Widget _buildHoraYDuracion() {
    final fechaTexto = _diaSeleccionado == 'hoy' ? 'Lun, 12 Dic' : 'Mar, 13 Dic';
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Text(
              'Horario $fechaTexto',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF131B2E),
                letterSpacing: 0.1,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F3FF),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Column(
              children: [
                GestureDetector(
                  onTap: _seleccionarHoraEntrada,
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAEDFF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.access_time,
                            size: 20, color: Color(0xFF0D5F30)),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Hora de Entrada',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF404940),
                            letterSpacing: 0.1,
                          ),
                        ),
                      ),
                      Text(
                        '${_horaEntrada.hour.toString().padLeft(2, '0')}:${_horaEntrada.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0D5F30),
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.edit_outlined,
                          size: 18, color: Color(0xFF707A6F)),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Divider(height: 1, color: Color(0xFFDAE2FD)),
                const SizedBox(height: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Duración de Estacionamiento',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF404940),
                        letterSpacing: 0.1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [1, 2, 3, 4, 6, 8, 12]
                          .map((h) => _buildDuracionChip(h))
                          .toList(),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(height: 1, color: Color(0xFFDAE2FD)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E7FF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.logout,
                          size: 20, color: Color(0xFF707A6F)),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Hora de Salida',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF404940),
                          letterSpacing: 0.1,
                        ),
                      ),
                    ),
                    Text(
                      _calcularHoraSalida(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF131B2E),
                        letterSpacing: -0.2,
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

  Widget _buildDuracionChip(int horas) {
    final isSelected = _horasSeleccionadas == horas;
    return GestureDetector(
      onTap: () => setState(() => _horasSeleccionadas = horas),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0D5F30) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? const Color(0xFF0D5F30) : const Color(0xFFBFC9BD),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          '${horas}h',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : const Color(0xFF131B2E),
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }

  Widget _buildDetalleCotizacion() {
    final tarifaBase = _horasSeleccionadas * 7.0;
    final servicioSeguro = 2.50;
    final descuento = 1.50;
    final total = tarifaBase + servicioSeguro - descuento;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              'Detalle de Cotización',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF131B2E),
                letterSpacing: 0.1,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F3FF),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Tarifa Base ($_horasSeleccionadas ${_horasSeleccionadas == 1 ? "hr" : "hrs"} × Bs 7.00)',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF404940),
                      ),
                    ),
                    Text(
                      'Bs ${tarifaBase.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF131B2E),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Text(
                          'Servicio & Seguro Garita',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF404940),
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(Icons.help_outline,
                            size: 13, color: Color(0xFF707A6F)),
                      ],
                    ),
                    Text(
                      'Bs ${servicioSeguro.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF131B2E),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.local_offer,
                            size: 14, color: Color(0xFF006E2D)),
                        SizedBox(width: 6),
                        Text(
                          'Promo Santa Cruz Conectada',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF006E2D),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '-Bs ${descuento.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF006E2D),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  height: 1,
                  color: const Color(0xFFDAE2FD),
                  margin: const EdgeInsets.symmetric(vertical: 2),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Total a Pagar',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF131B2E),
                            letterSpacing: -0.1,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Facturación electrónica vía NIT',
                          style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFF404940),
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Bs ${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0D5F30),
                        letterSpacing: -0.5,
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

  Widget _buildMetodosPago() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              'Método de Pago',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF131B2E),
                letterSpacing: 0.1,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _metodoSeleccionado = 'qr'),
            child: _buildMetodoPagoQR(),
          ),
          const SizedBox(height: 10),
          _buildMetodoPagoOption(
            'efectivo',
            Icons.payments,
            'Efectivo en Garita',
            'Paga directamente al operador al llegar',
            const Color(0xFF707A6F),
          ),
        ],
      ),
    );
  }

  Widget _buildMetodoPagoQR() {
    final isSelected = _metodoSeleccionado == 'qr';
    final total = (_horasSeleccionadas * 7.0) + 2.50 - 1.50;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFFFFFFF) : const Color(0xFFF2F3FF),
        borderRadius: BorderRadius.circular(16),
        border: isSelected
            ? Border.all(color: const Color(0xFF0D5F30), width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isSelected ? 0.08 : 0.04),
            blurRadius: isSelected ? 8 : 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF7CF994).withOpacity(0.2)
                      : const Color(0xFFEAEDFF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.qr_code_2,
                  size: 26,
                  color: Color(0xFF0D5F30),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'QR Simple Bolivia',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF131B2E),
                        letterSpacing: -0.1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: const [
                        Icon(Icons.check_circle,
                            size: 12, color: Color(0xFF006E2D)),
                        SizedBox(width: 4),
                        Text(
                          'Recomendado para pagos rápidos',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF006E2D),
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D5F30),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF0D5F30),
                      width: 2,
                    ),
                  ),
                  child: const Center(
                    child: Icon(Icons.check, size: 14, color: Colors.white),
                  ),
                ),
            ],
          ),
          if (isSelected) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF2F3FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Al confirmar, generaremos un QR para pagar con tu banco.',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF404940),
                        height: 1.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Bs ${total.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0D5F30),
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetodoPagoOption(
    String id,
    IconData icon,
    String title,
    String subtitle,
    Color iconColor,
  ) {
    final isSelected = _metodoSeleccionado == id;

    return GestureDetector(
      onTap: () => setState(() => _metodoSeleccionado = id),
      child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF2F3FF),
            borderRadius: BorderRadius.circular(16),
            border: isSelected
                ? Border.all(color: const Color(0xFF0D5F30), width: 2)
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E7FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: iconColor,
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
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF131B2E),
                        letterSpacing: -0.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF404940),
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF0D5F30)
                      : const Color(0xFFE2E7FF),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF0D5F30)
                        : const Color(0xFFBFC9BD),
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? Center(
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFFFFF),
                            shape: BoxShape.circle,
                          ),
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      );
    }

  Widget _buildCTAButton() {
    final total = (_horasSeleccionadas * 7.0) + 2.50 - 1.50;
    final vehiculoOk = _vehiculoSeleccionadoIndex != null;
    final plazaOk = _plazaSeleccionada != null;
    final habilitado = vehiculoOk && plazaOk;
    final vehiculoData = vehiculoOk
        ? _vehiculosRegistrados[_vehiculoSeleccionadoIndex!]
        : null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          if (!habilitado)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildReqChip('Vehículo', vehiculoOk),
                  const SizedBox(width: 10),
                  _buildReqChip('Plaza', plazaOk),
                ],
              ),
            ),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: habilitado
                  ? () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => PagoQRPage(
                            parqueoNombre: widget.parqueoNombre,
                            plazaSeleccionada: _plazaSeleccionada!,
                            vehiculoPlaca: vehiculoData!['placa']!,
                            vehiculoNombre:
                                '${vehiculoData['marca']} ${vehiculoData['modelo']}',
                            horasSeleccionadas: _horasSeleccionadas,
                            horaEntrada:
                                '${_horaEntrada.hour.toString().padLeft(2, '0')}:${_horaEntrada.minute.toString().padLeft(2, '0')}',
                            horaSalida: _calcularHoraSalida(),
                            totalPagar: total,
                          ),
                        ),
                      );
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D5F30),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFFBFC9BD),
                elevation: 4,
                shadowColor: const Color(0xFF0D5F30).withOpacity(0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.qr_code_2, size: 22),
                  const SizedBox(width: 10),
                  Text(
                    'Confirmar Reserva (Bs ${total.toStringAsFixed(2)})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Cancelación gratuita hasta 30 minutos antes del ingreso',
            style: TextStyle(
              fontSize: 11,
              color: const Color(0xFF404940).withOpacity(0.8),
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildReqChip(String label, bool done) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          done ? Icons.check_circle : Icons.radio_button_unchecked,
          size: 14,
          color: done ? const Color(0xFF006E2D) : const Color(0xFFBFC9BD),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: done ? const Color(0xFF006E2D) : const Color(0xFF707A6F),
            fontWeight: done ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
