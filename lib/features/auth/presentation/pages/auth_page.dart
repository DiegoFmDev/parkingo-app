import 'dart:ui';
import '../../data/repositories/http_registration_repository.dart';
import '../../domain/entities/registration.dart';
import 'registration_details_page.dart';
import '../providers/registration_draft.dart';
import 'package:flutter/material.dart';
import 'package:parkingo_app/features/otp/presentation/pages/otp_verification_page.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../conductor/presentation/pages/conductor_home_page.dart';
import '../../../propietario/presentation/pages/propietario_dashboard_page.dart';
import '../../../operador/presentation/pages/operador_panel_page.dart';
import '../../../admin/presentation/pages/admin_dashboard_page.dart';

/// Pantalla de Autenticación con segmented control (iOS style)
/// Por defecto muestra "Registrarse" primero para priorizar nuevos usuarios
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  
  // Controllers
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  // Estado
  bool _isRegisterMode = true; // Registrarse por defecto
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _pendingEmail;
  String? _emailError, _passwordError;
  final _registrationDraft = RegistrationDraft();
  final _registrationRepository = HttpRegistrationRepository();

  @override
  void initState() {
    super.initState();
    _loadPending();
    // Animación de pulso para el logo
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (_isLoading) return;
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    
    setState(() {
      _emailError = RegistrationValidation.email(email);
      _passwordError = _isRegisterMode ? RegistrationValidation.password(password) : (password.isEmpty ? 'Escribe tu contraseña.' : null);
    });
    if (_emailError != null || _passwordError != null) return;
    if (_isRegisterMode) {
      _openDetails(email, password);
      return;
    }

    _login(email, password);
  }

  Future<void> _login(String email, String password) async {
    setState(() => _isLoading = true);
    try {
      final session = await _registrationRepository.login(email, password);
      final Widget? targetPage = switch (session.role) {
        'DRIVER' => const ConductorHomePage(),
        'HOST' || 'PARKING_ADMIN' => const PropietarioDashboardPage(),
        'PARKING_OPERATOR' => const OperadorPanelPage(),
        'GENERAL_ADMIN' || 'SUPER_ADMIN' => const AdminDashboardPage(),
        _ => null,
      };
      if (targetPage == null) {
        throw const FormatException('Respuesta de sesión inválida o rol no soportado');
      }
      await SecureStorage.saveToken(session.token);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => targetPage),
      );
    } on AuthFailure catch (error) {
      if (!mounted) return;
      final message = error.message;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: AppColors.error),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo iniciar sesión. Inténtalo de nuevo.'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showUnavailable() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Esta opción aún no está disponible.')),
    );
  }

  void _handleGoogleSignIn() => _showUnavailable();
  void _handleAppleSignIn() => _showUnavailable();

  void _handleForgotPassword() => _showUnavailable();

  Future<void> _loadPending() async {
    try {
      final email = await SecureStorage.getPendingEmail();
      if (mounted) setState(() => _pendingEmail = email);
    } catch (_) { /* El acceso normal sigue disponible si falla el almacenamiento. */ }
  }

  Future<void> _openDetails(String email, String password) async {
    final verified = await Navigator.push<bool>(context, MaterialPageRoute(
      builder: (_) => RegistrationDetailsPage(email: email, password: password,
        repository: _registrationRepository, draft: _registrationDraft)));
    if (!mounted) return;
    if (verified == true) setState(() { _isRegisterMode = false; _passwordController.clear(); });
    await _loadPending();
  }

  Future<void> _resumeVerification() async {
    final email = _pendingEmail;
    if (email == null) return;
    final verified = await Navigator.push<bool>(context, MaterialPageRoute(
      builder: (_) => OtpVerificationPage(email: email, repository: _registrationRepository)));
    if (!mounted) return;
    if (verified == true) setState(() { _isRegisterMode = false; _emailController.text = email; });
    await _loadPending();
  }

  Widget _passwordStrength() {
    final score = RegistrationValidation.passwordScore(_passwordController.text);
    final label = score < 40 ? 'Débil' : score < 75 ? 'Aceptable' : 'Buena';
    final color = score < 40 ? AppColors.error : score < 75 ? Colors.orange : AppColors.secondary;
    return Padding(padding: const EdgeInsets.only(top: 12), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        LinearProgressIndicator(value: score / 100, color: color), const SizedBox(height: 6),
        Text('Fuerza orientativa: $label. Usa una contraseña larga y única.', style: AppTypography.captionSmall),
      ]));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // Header
                _buildHeader(),
                
                // Contenido scrollable
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: AppConstants.spaceXl),
                    child: Column(
                      children: [
                        const SizedBox(height: 8),
                        
                        // Logo y branding
                        _buildBrandingSection(),
                        
                        const SizedBox(height: 24),
                        
                        // Segmented Control (iOS style)
                        _buildSegmentedControl(),
                        
                        const SizedBox(height: 24),
                        
                        // Card principal
                        _buildMainCard(),
                        if (_pendingEmail != null) TextButton(
                          onPressed: _resumeVerification,
                          child: Text('Retomar verificación de $_pendingEmail'),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Security badges y footer
                        _buildSecurityFooter(),
                        
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Loading overlay
          if (_isLoading)
            Container(
              color: AppColors.surface.withValues(alpha: 0.8),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spaceXl),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.8),
        boxShadow: [
          BoxShadow(
            color: AppColors.onSurface.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Row(
            children: [
              // Botón back
              IconButton(
                onPressed: () => Navigator.pop(context),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.surfaceContainerLow.withValues(alpha: 0.8),
                ),
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
              
              const Spacer(),
              

              
              // "Acceso Seguro"
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lock,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Acceso Seguro',
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              
              const Spacer(),
              
              const SizedBox(width: 48), // Balance
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBrandingSection() {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            // Logo
            SizedBox(
              height: 80, 
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  'assets/images/parkingo-logo.png',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 80,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.onSurface.withValues(alpha: 0.1),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.local_parking,
                        size: 40,
                        color: AppColors.primary,
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 12),
        
        // Título
        Text(
          'Crea tu cuenta o inicia sesión',
          style: AppTypography.headlineLarge.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
        
        const SizedBox(height: 4),
        
        // Subtítulo
        Text(
          'Accede a la red de parqueos inteligentes\nen Santa Cruz de la Sierra',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        
        const SizedBox(height: 12),
        
        // Badge de ubicación
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainer,
            borderRadius: BorderRadius.circular(AppConstants.radiusFull),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.location_on,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                'Red 1er al 4to Anillo • Equipetrol • Centro',
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSegmentedControl() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppConstants.radiusXl),
      ),
      child: Stack(
        children: [
          // Indicador animado
          AnimatedAlign(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            alignment: _isRegisterMode ? Alignment.centerLeft : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(AppConstants.radiusLg),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.onSurface.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Botones
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() => _isRegisterMode = true);
                  },
                  child: Container(
                    height: 40,
                    alignment: Alignment.center,
                    child: Text(
                      'Registrarse',
                      style: AppTypography.labelLarge.copyWith(
                        color: _isRegisterMode ? AppColors.primary : AppColors.onSurfaceVariant,
                        fontWeight: _isRegisterMode ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() => _isRegisterMode = false);
                  },
                  child: Container(
                    height: 40,
                    alignment: Alignment.center,
                    child: Text(
                      'Iniciar Sesión',
                      style: AppTypography.labelLarge.copyWith(
                        color: !_isRegisterMode ? AppColors.primary : AppColors.onSurfaceVariant,
                        fontWeight: !_isRegisterMode ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMainCard() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.onSurface.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // === BOTONES SOCIALES ARRIBA ===
          _buildSocialButton(
            label: 'Continuar con Google',
            onPressed: _handleGoogleSignIn,
            isGoogle: true,
          ),
          
          const SizedBox(height: 10),
          
          _buildSocialButton(
            label: 'Continuar con Apple',
            onPressed: _handleAppleSignIn,
            isApple: true,
          ),
          
          const SizedBox(height: 20),
          
          // Divider
          Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'O CON TU CORREO',
                  style: AppTypography.captionSmall.copyWith(
                    color: AppColors.onSurfaceVariant,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const Expanded(child: Divider()),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // === FORMULARIO ABAJO ===
          // Email
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Correo electrónico',
                    style: AppTypography.labelMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  // Badge "Válido" (opcional)
                  if (_emailController.text.isNotEmpty && RegistrationValidation.email(_emailController.text) == null)
                    Text(
                      'Válido',
                      style: AppTypography.captionSmall.copyWith(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppConstants.radiusXl),
                ),
                child: TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: AppTypography.bodyMedium,
                  decoration: InputDecoration(
                    errorText: _emailError,
                    hintText: 'ejemplo@correo.com',
                    hintStyle: AppTypography.bodyMedium.copyWith(
                      color: AppColors.outline,
                    ),
                    prefixIcon: const Icon(
                      Icons.mail_outline,
                      size: 20,
                      color: AppColors.outline,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  onChanged: (value) => setState(() {}),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 14),
          
          // Password
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Contraseña',
                    style: AppTypography.labelMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  // "¿Olvidaste tu contraseña?" solo en login
                  if (!_isRegisterMode)
                    GestureDetector(
                      onTap: _handleForgotPassword,
                      child: Text(
                        '¿Olvidaste tu contraseña?',
                        style: AppTypography.captionSmall.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppConstants.radiusXl),
                ),
                child: TextField(
                  controller: _passwordController,
                  autocorrect: false,
                  enableSuggestions: false,
                  onChanged: (_) => setState(() {}),
                  obscureText: _obscurePassword,
                  style: AppTypography.bodyMedium,
                  decoration: InputDecoration(
                    errorText: _passwordError,
                    hintText: _isRegisterMode ? 'Mínimo 6 caracteres' : 'Ingresa tu contraseña',
                    hintStyle: AppTypography.bodyMedium.copyWith(
                      color: AppColors.outline,
                    ),
                    prefixIcon: const Icon(
                      Icons.key_outlined,
                      size: 20,
                      color: AppColors.outline,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        size: 20,
                        color: AppColors.outline,
                      ),
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          if (_isRegisterMode) _passwordStrength(),

          // Hint helper (cambia según modo)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppConstants.radiusLg),
            ),
            child: Row(
              children: [
                Icon(
                  _isRegisterMode ? Icons.mark_email_read_outlined : Icons.speed,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _isRegisterMode
                        ? 'Te enviaremos un código seguro de confirmación a tu correo.'
                        : 'Acceso instantáneo a tus reservas activas y garitas.',
                    style: AppTypography.captionSmall.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Botón principal
          ElevatedButton(
            onPressed: _isLoading ? null : _handleSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryContainer,
              foregroundColor: AppColors.onPrimary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _isRegisterMode ? 'Continuar' : 'Iniciar Sesión',
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward, size: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialButton({
    required String label,
    required VoidCallback onPressed,
    bool isGoogle = false,
    bool isApple = false,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isApple ? AppColors.inverseSurface : AppColors.surfaceContainerLow,
        foregroundColor: isApple ? AppColors.inverseOnSurface : AppColors.onSurface,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusXl),
        ),
        elevation: 2,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isGoogle ? Icons.g_mobiledata : Icons.apple,
            size: 24,
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: AppTypography.labelLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityFooter() {
    return Column(
      children: [
        // Badge de seguridad
        Container(
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.secondaryFixed.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(AppConstants.radiusFull),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.verified_user,
                size: 15,
                color: AppColors.secondary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Protege tu cuenta con una contraseña única',
                  style: AppTypography.captionSmall.copyWith(
                    color: AppColors.onSecondaryFixed,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 12),
        
        // Legal
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: AppTypography.captionSmall.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
              children: const [
                TextSpan(text: 'En el siguiente paso podrás leer y aceptar los '),
                TextSpan(
                  text: 'Términos de Servicio',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextSpan(text: ' y la '),
                TextSpan(
                  text: 'Política de Privacidad',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextSpan(text: ' de ParkinGo Bolivia S.R.L.'),
              ],
            ),
          ),
        ),
        
        const SizedBox(height: 12),
        
        // Footer con "En línea"
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Hecho para conductores de Santa Cruz',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.outline,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '•',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.outline,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              'En línea',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.secondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
