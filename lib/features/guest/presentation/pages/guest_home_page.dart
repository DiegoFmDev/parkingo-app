import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../auth/presentation/pages/auth_page.dart';

/// Home para usuarios NO autenticados (Modo Invitado)
/// Permite explorar parqueos disponibles sin login
/// Muestra modal al intentar reservar o usar funciones premium
class GuestHomePage extends StatefulWidget {
  const GuestHomePage({super.key});

  @override
  State<GuestHomePage> createState() => _GuestHomePageState();
}

class _GuestHomePageState extends State<GuestHomePage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'Todos';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAuthModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _AuthRequiredModal(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        children: [
          // Contenido principal
          CustomScrollView(
            slivers: [
              // Header flotante
              _buildHeader(),
              
              // Mapa interactivo
              SliverToBoxAdapter(
                child: _buildMapSection(),
              ),
              
              // Barra de búsqueda y filtros
              SliverToBoxAdapter(
                child: _buildSearchAndFilters(),
              ),
              
              // Sección "Cerca de ti ahora"
              SliverToBoxAdapter(
                child: _buildSectionHeader(),
              ),
              
              // Carrusel horizontal de parqueos
              SliverToBoxAdapter(
                child: _buildParkingCarousel(),
              ),
              
              // Banner "¿Por qué ParkinGo?"
              SliverToBoxAdapter(
                child: _buildWhyParkinGoBanner(),
              ),
              
              // Espaciado para bottom nav
              const SliverToBoxAdapter(
                child: SizedBox(height: 80),
              ),
            ],
          ),
          
          // Bottom Navigation
          _buildBottomNav(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SliverAppBar(
      floating: true,
      snap: true,
      elevation: 0,
      backgroundColor: AppColors.surface.withValues(alpha: 0.9),
      surfaceTintColor: Colors.transparent,
      flexibleSpace: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            color: Colors.transparent,
          ),
        ),
      ),
      toolbarHeight: 80,
      title: Row(
        children: [
          // Logo
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppConstants.radiusXl),
              color: AppColors.primaryContainer,
              boxShadow: [
                BoxShadow(
                  color: AppColors.onSurface.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.local_parking,
              size: 22,
              color: AppColors.onPrimary,
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Brand y badges
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      'ParkinGo',
                      style: AppTypography.titleSmall.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Modo Invitado',
                  style: AppTypography.captionSmall.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          
          // Botón "Acceder"
          ElevatedButton.icon(
            onPressed: () {
              // Navegar a pantalla de auth
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AuthPage(),
                ),
              );
            },
            icon: const Icon(Icons.login, size: 18),
            label: const Text('Acceder'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              elevation: 2,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusFull),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapSection() {
    return Container(
      height: 360,
      color: AppColors.surfaceContainerLow,
      child: Stack(
        children: [
          // Placeholder del mapa (TODO: Integrar Google Maps o Mapbox)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuDmgMRZhjNPFl5aK9ZBUxCDgSmqwEcrihoFvwbqgxk53nkw5bCzoB6rdiWAwKW43s8Old50cFvJEWhh7b96G5Y1Ucl9hFHWL9O0qVm5pLkaJufWuwX-MoXiV59JaHs9mEXCltNophN2oWsdS5QK8QmGGsd700HPBNbi-lf6rMP1ZybegAafoiUD5_sSTeGNWzf3vxzfoapOcK7PVGkI6msU1tW35qVoWV_xBLEbVccK5XX0sGQTct4',
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          
          // Gradiente overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.surface.withValues(alpha: 0.8),
                    Colors.transparent,
                    AppColors.surface,
                  ],
                ),
              ),
            ),
          ),
          
          // Banner superior "Modo Explorador"
          Positioned(
            top: 12,
            left: AppConstants.spaceXl,
            right: AppConstants.spaceXl,
            child: Container(
              padding: const EdgeInsets.all(AppConstants.spaceSm),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(AppConstants.radiusXl),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.onSurface.withValues(alpha: 0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.secondaryContainer,
                    ),
                    child: const Icon(
                      Icons.waving_hand,
                      size: 18,
                      color: AppColors.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Modo Explorador',
                          style: AppTypography.labelLarge.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Santa Cruz de la Sierra',
                          style: AppTypography.captionSmall.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _showAuthModal,
                    icon: const Text('Registrarme'),
                    label: const Icon(Icons.arrow_forward, size: 14),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      elevation: 2,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Pins de parqueos (simplificados por ahora)
          // TODO: [Maps] Reemplazar con marcadores reales de Google Maps
          _buildParkingPin(top: 112, left: 60, price: 6, available: 8, isSelected: true),
          _buildParkingPin(top: 96, right: 80, price: 5, available: 4),
          _buildParkingPin(top: 192, left: 200, price: 7, available: 0),
          _buildParkingPin(top: 208, left: 40, price: 4, available: 3),
          
          // Botones flotantes de mapa
          Positioned(
            bottom: 12,
            right: AppConstants.spaceXl,
            child: Column(
              children: [
                FloatingActionButton.small(
                  onPressed: () {},
                  backgroundColor: AppColors.surfaceContainerLowest.withValues(alpha: 0.9),
                  foregroundColor: AppColors.primary,
                  elevation: 4,
                  child: const Icon(Icons.my_location),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  onPressed: () {},
                  backgroundColor: AppColors.surfaceContainerLowest.withValues(alpha: 0.9),
                  foregroundColor: AppColors.onSurfaceVariant,
                  elevation: 4,
                  child: const Icon(Icons.layers),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParkingPin({
    double? top,
    double? left,
    double? right,
    required int price,
    required int available,
    bool isSelected = false,
  }) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      child: GestureDetector(
        onTap: _showAuthModal,
        child: Column(
          children: [
            // Badge de precio
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.onSurface.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Bs $price',
                    style: AppTypography.labelMedium.copyWith(
                      color: isSelected ? AppColors.onPrimary : AppColors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '/h',
                    style: AppTypography.captionSmall.copyWith(
                      color: isSelected 
                          ? AppColors.onPrimaryContainer 
                          : AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 4),
            
            // Badge de disponibilidad
            if (available > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.secondaryContainer,
                  borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.onSurface.withValues(alpha: 0.1),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Text(
                  '$available libres',
                  style: AppTypography.captionSmall.copyWith(
                    color: AppColors.onSecondaryContainer,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.errorContainer,
                  borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                ),
                child: Text(
                  'Lleno',
                  style: AppTypography.captionSmall.copyWith(
                    color: AppColors.onErrorContainer,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
              ),
            
            // Punta del pin
            Container(
              width: 10,
              height: 10,
              transform: Matrix4.rotationZ(0.785398), // 45 grados
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spaceXl),
      transform: Matrix4.translationValues(0, -24, 0),
      child: Column(
        children: [
          // Barra de búsqueda
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppConstants.radiusXl),
              boxShadow: [
                BoxShadow(
                  color: AppColors.onSurface.withValues(alpha: 0.1),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                const Padding(
                  padding: EdgeInsets.all(AppConstants.spaceSm),
                  child: Icon(
                    Icons.search,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Equipetrol, Casco Viejo, Monseñor...',
                      hintStyle: AppTypography.bodyMedium.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                      border: InputBorder.none,
                    ),
                    style: AppTypography.bodyMedium,
                  ),
                ),
                IconButton(
                  onPressed: _showAuthModal,
                  icon: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(AppConstants.radiusLg),
                    ),
                    child: const Icon(
                      Icons.tune,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: AppConstants.spaceSm),
          
          // Filtros rápidos
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('Todos', icon: Icons.verified, isSelected: true),
                _buildFilterChip('Techado', icon: Icons.roofing),
                _buildFilterChip('QR Simple', icon: Icons.qr_code_2),
                _buildFilterChip('Cámaras 24/7', icon: Icons.videocam),
                _buildFilterChip('Lavado', icon: Icons.local_car_wash),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, {required IconData icon, bool isSelected = false}) {
    return Padding(
      padding: const EdgeInsets.only(right: AppConstants.spaceXs),
      child: FilterChip(
        selected: isSelected,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? AppColors.onPrimary : AppColors.secondary,
            ),
            const SizedBox(width: 6),
            Text(label),
          ],
        ),
        onSelected: (selected) {
          setState(() {
            _selectedFilter = label;
          });
        },
        backgroundColor: AppColors.surfaceContainerLow,
        selectedColor: AppColors.primary,
        labelStyle: AppTypography.labelMedium.copyWith(
          color: isSelected ? AppColors.onPrimary : AppColors.onSurface,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
    );
  }

  Widget _buildSectionHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.spaceXl,
        AppConstants.spaceLg,
        AppConstants.spaceXl,
        AppConstants.spaceXs,
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.secondaryFixedDim,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Cerca de ti ahora',
            style: AppTypography.headlineMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Text(
            '24 libres',
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParkingCarousel() {
    return SizedBox(
      height: 200,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppConstants.spaceXl),
        children: [
          _buildParkingCard(
            zone: 'Equipetrol · 2do Anillo',
            name: 'Parqueo San Martín',
            availableSpots: 8,
            pricePerHour: 6,
            features: ['Techado', 'QR Simple'],
            description: 'A 120m de Mall Las Brisas y bancos. Garita con barrera inteligente.',
          ),
          const SizedBox(width: AppConstants.spaceMd),
          _buildParkingCard(
            zone: 'Casco Viejo · Plaza 24',
            name: 'Garaje Central 24 Sep',
            availableSpots: 4,
            pricePerHour: 5,
            features: ['Cámaras 24/7'],
            description: 'Frente a la Catedral Metropolitana. Acceso seguro 24 horas.',
          ),
        ],
      ),
    );
  }

  Widget _buildParkingCard({
    required String zone,
    required String name,
    required int availableSpots,
    required int pricePerHour,
    required List<String> features,
    required String description,
  }) {
    return Container(
      width: 300,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppConstants.radiusXl),
        boxShadow: [
          BoxShadow(
            color: AppColors.onSurface.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spaceMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        zone.toUpperCase(),
                        style: AppTypography.captionSmall.copyWith(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        name,
                        style: AppTypography.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _showAuthModal,
                  icon: Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.surfaceContainer,
                    ),
                    child: const Icon(
                      Icons.favorite_border,
                      size: 18,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: AppConstants.spaceSm),
            
            // Tags
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryContainer,
                    borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                  ),
                  child: Text(
                    '$availableSpots plazas libres',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.onSecondaryContainer,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ),
                ...features.map((feature) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                  ),
                  child: Text(
                    feature,
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                )),
              ],
            ),
            
            const SizedBox(height: AppConstants.spaceSm),
            
            // Description
            Text(
              description,
              style: AppTypography.captionSmall.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            
            const Spacer(),
            
            // Footer
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TARIFA',
                      style: AppTypography.captionSmall.copyWith(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 10,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          'Bs $pricePerHour',
                          style: AppTypography.headlineLarge.copyWith(
                            color: AppColors.primary,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '/h',
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: _showAuthModal,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryContainer,
                    foregroundColor: AppColors.onPrimary,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusXl),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Text('Reservar Lugar'),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right, size: 16),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWhyParkinGoBanner() {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.spaceXl),
      child: Container(
        padding: const EdgeInsets.all(AppConstants.spaceMd),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppConstants.radiusXl),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '¿POR QUÉ PARKINGO?',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: AppConstants.spaceSm),
            Row(
              children: [
                Expanded(
                  child: _buildValueProp(
                    icon: Icons.qr_code_scanner,
                    text: 'Entrada directa sin ticket impreso',
                  ),
                ),
                const SizedBox(width: AppConstants.spaceSm),
                Expanded(
                  child: _buildValueProp(
                    icon: Icons.price_check,
                    text: 'Pago exacto con QR Simple',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildValueProp({required IconData icon, required String text}) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spaceSm),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.secondary,
            size: 22,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTypography.captionSmall.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.9),
          boxShadow: [
            BoxShadow(
              color: AppColors.onSurface.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.explore, 'Explorar', isSelected: true),
                _buildNavItem(Icons.near_me, 'Cerca de mí'),
                _buildNavItem(Icons.payments, 'Tarifas'),
                _buildNavItem(Icons.account_circle, 'Mi Cuenta'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, {bool isSelected = false}) {
    return InkWell(
      onTap: isSelected ? null : _showAuthModal,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: isSelected ? AppColors.primary : AppColors.onSurfaceVariant,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTypography.captionSmall.copyWith(
                color: isSelected ? AppColors.primary : AppColors.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Modal que se muestra cuando el usuario invitado intenta usar funciones premium
class _AuthRequiredModal extends StatelessWidget {
  const _AuthRequiredModal();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spaceLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Grabber
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.outlineVariant,
                  borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                ),
              ),
              
              const SizedBox(height: AppConstants.spaceSm),
              
              // Botón cerrar
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.surfaceContainer,
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 18,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              
              // Icono
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.secondaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(
                      Icons.lock_open,
                      size: 32,
                      color: AppColors.primary,
                    ),
                    Positioned(
                      top: -4,
                      right: -4,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary,
                        ),
                        child: const Icon(
                          Icons.local_parking,
                          size: 14,
                          color: AppColors.onPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: AppConstants.spaceLg),
              
              // Título
              Text(
                '¡Únete a ParkinGo para Reservar!',
                style: AppTypography.headlineLarge.copyWith(
                  fontSize: 24,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: AppConstants.spaceSm),
              
              // Descripción
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                    children: const [
                      TextSpan(
                        text: 'Para asegurar tu plaza en vivo, pagar con ',
                      ),
                      TextSpan(
                        text: 'QR Simple',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                      ),
                      TextSpan(
                        text: ' y abrir garitas con tu ',
                      ),
                      TextSpan(
                        text: 'Pase Digital',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                      ),
                      TextSpan(
                        text: ' en Santa Cruz, necesitas una cuenta gratis en menos de 1 minuto.',
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: AppConstants.spaceLg),
              
              // Trust badges
              Container(
                padding: const EdgeInsets.all(AppConstants.spaceSm),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppConstants.radiusXl),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.flash_on,
                      size: 16,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Confirmación al instante',
                      style: AppTypography.captionSmall,
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.outlineVariant,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.security,
                      size: 16,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Pase cifrado',
                      style: AppTypography.captionSmall,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: AppConstants.spaceLg),
              
              // Botón principal
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Navegar a registro (tab index 1)
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AuthPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.person_add, size: 20),
                  label: const Text('Crear Cuenta Gratis'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryContainer,
                    foregroundColor: AppColors.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusXl),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: AppConstants.spaceSm),
              
              // Botón secundario
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    // Navegar a login (tab index 0)
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AuthPage(),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.onSurface,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusXl),
                    ),
                  ),
                  child: const Text('Ya tengo cuenta · Iniciar Sesión'),
                ),
              ),
              
              const SizedBox(height: AppConstants.spaceSm),
              
              // Botón terciario
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Seguir explorando como invitado',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
