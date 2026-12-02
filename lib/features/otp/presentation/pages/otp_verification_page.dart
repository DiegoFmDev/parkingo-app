import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/presentation/widgets/auth_flow_layout.dart';
import '../../../auth/data/repositories/http_registration_repository.dart';
import '../../../auth/domain/entities/registration.dart';
import '../../../auth/domain/repositories/registration_repository.dart';
import '../../../auth/presentation/providers/auth_operation.dart';

class OtpVerificationPage extends StatefulWidget {
  final String email;
  final bool requiresReview;
  final DateTime Function()? now;
  final RegistrationRepository? repository;
  const OtpVerificationPage({
    super.key,
    required this.email,
    this.repository,
    this.now,
    this.requiresReview = false,
  });
  @override
  State<OtpVerificationPage> createState() => _OtpVerificationPageState();
}

class _OtpVerificationPageState extends State<OtpVerificationPage> {
  final _code = TextEditingController();
  final _operation = AuthOperation();
  late final RegistrationRepository _repository;
  Timer? _timer;
  late DateTime _resendAt;
  DateTime get _now => widget.now?.call() ?? DateTime.now();
  bool _leaving = false;
  String? _notice;
  int get _seconds => _resendAt.difference(_now).inSeconds.clamp(0, 60);

  @override
  void initState() {
    super.initState();
    _resendAt = _now.add(const Duration(seconds: 60));
    _repository = widget.repository ?? HttpRegistrationRepository();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    _operation.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_operation.busy || !RegistrationValidation.validOtp(_code.text)) return;
    FocusScope.of(context).unfocus();
    final ok = await _operation.run(() async {
      await _repository.verify(widget.email, _code.text);
      await SecureStorage.clearPendingEmail();
    });
    if (!mounted || !ok) return;
    setState(() => _leaving = true);
    // Habilitar PopScope antes de cerrar programáticamente.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.requiresReview
                ? 'Correo verificado. Tu documentación queda pendiente de revisión.'
                : 'Correo verificado. Inicia sesión con tu contraseña.',
          ),
        ),
      );
      Navigator.pop(context, true);
    });
  }

  Future<void> _resend() async {
    if (_operation.busy || _seconds > 0) return;
    final ok = await _operation.run(() => _repository.resend(widget.email));
    if (!mounted || !ok) return;
    setState(() {
      _resendAt = _now.add(const Duration(seconds: 60));
      _code.clear();
      _notice = 'Nuevo código enviado. Usa el último correo recibido.';
    });
  }

  Future<void> _leave() async {
    if (_operation.busy) return;
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Continuar después?'),
        content: const Text(
          'Tu registro ya fue enviado. Podrás retomar la verificación desde la pantalla de acceso. El código vence a los 15 minutos; si expira, solicita otro.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Seguir aquí'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Volver'),
          ),
        ],
      ),
    );
    if (!mounted || leave != true) return;
    setState(() => _leaving = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context, false);
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _operation,
    builder: (context, _) => PopScope<bool>(
      canPop: _leaving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: AuthFlowLayout(
        title: 'Verifica tu correo',
        subtitle: widget.email,
        onBack: _operation.busy ? null : _leave,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.mark_email_read_outlined,
                  color: AppColors.primary,
                  size: 30,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Revisa tu correo',
              textAlign: TextAlign.center,
              style: AppTypography.titleSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Escribe el código de 6 dígitos que te enviamos. Si no lo encuentras, revisa spam.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _code,
              enabled: !_operation.busy,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              textAlign: TextAlign.center,
              style: AppTypography.headlineMedium.copyWith(
                letterSpacing: 5,
                color: AppColors.primary,
              ),
              decoration: AuthFlowLayout.input('Código de verificación'),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _verify(),
            ),
            const SizedBox(height: 16),
            if (_operation.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  _operation.error!,
                  style: const TextStyle(color: AppColors.error),
                ),
              ),
            if (_notice != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(_notice!),
              ),
            FilledButton(
              onPressed:
                  _operation.busy ||
                      !RegistrationValidation.validOtp(_code.text)
                  ? null
                  : _verify,
              child: Text(_operation.busy ? 'Procesando…' : 'Verificar correo'),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                TextButton(
                  onPressed: _operation.busy || _seconds > 0 ? null : _resend,
                  child: Text(
                    _seconds > 0
                        ? 'Reenviar en $_seconds s'
                        : 'Reenviar código',
                  ),
                ),
                TextButton(
                  onPressed: _operation.busy ? null : _leave,
                  child: const Text('Continuar después'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Tu código vence en 15 minutos. Puedes solicitar uno nuevo si lo necesitas.',
              textAlign: TextAlign.center,
              style: AppTypography.captionSmall.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
