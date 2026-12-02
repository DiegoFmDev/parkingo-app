import 'package:flutter/material.dart';

/// 📱 Pantalla: Selector de Rol (Conductor vs Propietario)
/// 
/// **Diseño HTML:** 0.4_selecci_n_de_rol_post_registro/code.html
/// 
/// **Funcionalidad:**
/// - Tarjetas grandes para seleccionar rol
/// - Ilustraciones de conductor y propietario
/// - Descripción de cada rol
/// - Posibilidad de seleccionar ambos roles
/// - Animación de selección
/// 
/// **TODO:**
/// - [ ] Implementar UI según diseño HTML
/// - [ ] Cards de Conductor y Propietario
/// - [ ] Ilustraciones SVG/PNG
/// - [ ] Animación de selección
/// - [ ] Guardar rol seleccionado
/// - [ ] Navegar a Home correspondiente
class RoleSelectorPage extends StatelessWidget {
  const RoleSelectorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Selecciona tu rol')),
      body: const Center(
        child: Text('TODO: Implementar Role Selector'),
      ),
    );
  }
}
