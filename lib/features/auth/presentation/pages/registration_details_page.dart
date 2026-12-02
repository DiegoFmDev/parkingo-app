import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/registration.dart';
import '../../domain/repositories/registration_repository.dart';
import '../providers/auth_operation.dart';
import '../providers/registration_draft.dart';
import '../widgets/terms_dialog.dart';
import '../widgets/auth_flow_layout.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../otp/presentation/pages/otp_verification_page.dart';

class RegistrationDetailsPage extends StatefulWidget {
  final String email, password;
  final RegistrationRepository repository;
  final RegistrationDraft? draft;
  const RegistrationDetailsPage({
    super.key,
    required this.email,
    required this.password,
    required this.repository,
    this.draft,
  });
  @override
  State<RegistrationDetailsPage> createState() =>
      _RegistrationDetailsPageState();
}

class _RegistrationDetailsPageState extends State<RegistrationDetailsPage> {
  final _form = GlobalKey<FormState>();
  final _operation = AuthOperation();
  final _first = TextEditingController(), _last = TextEditingController();
  final _ci = TextEditingController(), _phone = TextEditingController();
  String _role = 'DRIVER';
  String? _gender, _documentError;
  DateTime? _birthDate;
  RegistrationDocument? _document;
  bool _accepted = false,
      _termsRead = false,
      _submitted = false,
      _picking = false;

  @override
  void initState() {
    super.initState();
    final draft = widget.draft;
    if (draft == null) return;
    _first.text = draft.firstName;
    _last.text = draft.lastName;
    _ci.text = draft.ci;
    _phone.text = draft.phone;
    _role = draft.role;
    _gender = draft.gender;
    _birthDate = draft.birthDate;
    _document = draft.document;
    _termsRead = draft.termsRead;
    _accepted = draft.accepted;
    _submitted = draft.submittedEmail == widget.email;
  }

  @override
  void dispose() {
    final draft = widget.draft;
    if (draft != null) {
      draft.firstName = _first.text;
      draft.lastName = _last.text;
      draft.ci = _ci.text;
      draft.phone = _phone.text;
      draft.role = _role;
      draft.gender = _gender;
      draft.birthDate = _birthDate;
      draft.document = _document;
      draft.termsRead = _termsRead;
      draft.accepted = _accepted;
      draft.submittedEmail = _submitted ? widget.email : null;
    }
    for (final c in [_first, _last, _ci, _phone]) {
      c.dispose();
    }
    _operation.dispose();
    super.dispose();
  }

  Future<void> _pickDocument() async {
    setState(() {
      _picking = true;
      _documentError = null;
    });
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: false,
        withReadStream: true,
      );
      if (!mounted || result == null) return;
      final file = result.files.single;
      if (file.size > 10 * 1024 * 1024 || file.readStream == null) {
        setState(
          () => _documentError =
              'Selecciona un PDF de hasta 10 MB que pueda leerse.',
        );
        return;
      }
      final buffer = BytesBuilder(copy: false);
      await for (final chunk in file.readStream!) {
        buffer.add(chunk);
        if (buffer.length > 10 * 1024 * 1024) {
          throw const AuthFailure('El documento supera los 10 MB.');
        }
      }
      if (!mounted) return;
      final document = RegistrationDocument(file.name, buffer.takeBytes());
      setState(() {
        _documentError = document.error;
        _document = document.error == null ? document : null;
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => _documentError =
              'No pudimos abrir el archivo. Inténtalo nuevamente.',
        );
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _openTerms() async {
    final read = await showDialog<bool>(
      context: context,
      builder: (_) => TermsDialog(repository: widget.repository),
    );
    if (mounted && read == true) setState(() => _termsRead = true);
  }

  Future<void> _verify() async {
    final verified = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => OtpVerificationPage(
          email: widget.email,
          repository: widget.repository,
          requiresReview: _role != 'DRIVER',
        ),
      ),
    );
    if (mounted && verified == true) Navigator.pop(context, true);
  }

  Future<void> _submit() async {
    if (_operation.busy || _picking) return;
    if (_submitted) {
      await _verify();
      return;
    }
    if (!_form.currentState!.validate()) return;
    if (_role != 'DRIVER' && _document == null) {
      setState(
        () => _documentError = 'Adjunta la documentación de respaldo en PDF.',
      );
      return;
    }
    final ok = await _operation.run(() async {
      await SecureStorage.savePendingEmail(widget.email);
      await widget.repository.register(
        RegistrationDetails(
          email: widget.email,
          password: widget.password,
          firstName: _first.text.trim(),
          lastName: _last.text.trim(),
          ci: _ci.text.trim(),
          roleName: _role,
          acceptedTerms: _accepted,
          gender: _gender,
          phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
          birthDate: _birthDate?.toIso8601String().substring(0, 10),
        ),
        _document,
      );
      _submitted = true;
      await SecureStorage.savePendingEmail(widget.email);
    });
    if (mounted && ok) await _verify();
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    bool required = true,
    TextInputType? keyboardType,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      controller: controller,
      enabled: !_submitted,
      keyboardType: keyboardType,
      textInputAction: TextInputAction.next,
      style: AppTypography.bodyMedium,
      decoration: AuthFlowLayout.input(
        label,
        icon: controller == _ci
            ? Icons.badge_outlined
            : controller == _phone
            ? Icons.phone_outlined
            : Icons.person_outline,
      ),
      validator: required ? RegistrationValidation.requiredText : null,
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _operation,
    builder: (context, _) => PopScope(
      canPop: !_operation.busy,
      child: AuthFlowLayout(
        title: 'Completa tu cuenta',
        subtitle: widget.email,
        onBack: _operation.busy ? null : () => Navigator.maybePop(context),
        child: Form(
          key: _form,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Datos personales', style: AppTypography.titleSmall),
              const SizedBox(height: 6),
              Text(
                'Los campos con * son obligatorios.',
                style: AppTypography.captionSmall.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              if (_submitted)
                const Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: Text(
                    'Tu registro fue enviado. Continúa con el código recibido; no necesitas registrarte otra vez.',
                  ),
                ),
              AbsorbPointer(
                absorbing: _operation.busy || _submitted,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _field('Nombre(s) *', _first),
                    _field('Apellido(s) *', _last),
                    _field('CI / documento de identidad *', _ci),
                    _field(
                      'Teléfono (opcional)',
                      _phone,
                      required: false,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tu perfil en ParkinGo',
                      style: AppTypography.titleSmall,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _role,
                      isExpanded: true,
                      decoration: AuthFlowLayout.input(
                        '¿Cómo usarás ParkinGo?',
                        icon: Icons.local_parking_outlined,
                      ),
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.onSurface,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'DRIVER',
                          child: Text('Conductor'),
                        ),
                        DropdownMenuItem(
                          value: 'HOST',
                          child: Text('Anfitrión'),
                        ),
                        DropdownMenuItem(
                          value: 'PARKING_ADMIN',
                          child: Text(
                            'Administrador de parqueo',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      onChanged: (value) => setState(() {
                        _role = value!;
                        _documentError = null;
                      }),
                    ),
                    if (_role != 'DRIVER') ...[
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          Text(
                            _role == 'HOST'
                                ? 'Documentación de Respaldo (Anfitrión de Parqueo) *'
                                : 'Documentación de Respaldo (Administrador de Parqueo) *',
                            style: AppTypography.labelLarge.copyWith(
                              color: AppColors.onSurface,
                            ),
                          ),
                          Text(
                            'Solo formato PDF',
                            style: AppTypography.labelLarge.copyWith(
                              color: AppColors.secondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Material(
                        color: AppColors.surfaceContainerLow.withValues(
                          alpha: 0.55,
                        ),
                        shape: RoundedRectangleBorder(
                          side: const BorderSide(
                            color: AppColors.outlineVariant,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: _picking ? null : _pickDocument,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 20,
                            ),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondary.withValues(
                                      alpha: 0.1,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.picture_as_pdf,
                                    color: AppColors.secondary,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  _picking
                                      ? 'Abriendo archivos…'
                                      : _document?.name ??
                                            'Toca aquí para adjuntar tu PDF',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.labelLarge.copyWith(
                                    color: AppColors.onSurface,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Documento de derecho propietario, contrato de alquiler o acreditación de espacio.',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.captionSmall.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Máximo 10 MB',
                                  style: AppTypography.captionSmall.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (_documentError != null)
                        Text(
                          _documentError!,
                          style: const TextStyle(color: AppColors.error),
                        ),
                    ],
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _gender,
                      isExpanded: true,
                      decoration: AuthFlowLayout.input('Sexo (opcional)'),
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.onSurface,
                      ),
                      items: const [
                        DropdownMenuItem(value: 'M', child: Text('Masculino')),
                        DropdownMenuItem(value: 'F', child: Text('Femenino')),
                        DropdownMenuItem(
                          value: 'U',
                          child: Text('Otro / no especificado'),
                        ),
                      ],
                      onChanged: (value) => _gender = value,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          icon: const Icon(Icons.calendar_month),
                          label: Text(
                            _birthDate == null
                                ? 'Fecha de nacimiento (opcional)'
                                : '${_birthDate!.day}/${_birthDate!.month}/${_birthDate!.year}',
                          ),
                          onPressed: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _birthDate ?? DateTime(2000),
                              firstDate: DateTime(1900),
                              lastDate: DateTime.now(),
                            );
                            if (mounted && date != null) {
                              setState(() => _birthDate = date);
                            }
                          },
                        ),
                        if (_birthDate != null)
                          TextButton(
                            onPressed: () => setState(() => _birthDate = null),
                            child: const Text('Quitar fecha'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FormField<bool>(
                      validator: (_) => _accepted
                          ? null
                          : 'Lee y acepta los términos para continuar.',
                      builder: (state) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            value: _accepted,
                            title: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  'He leído y acepto obligatoriamente los ',
                                  style: AppTypography.labelLarge.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                                InkWell(
                                  onTap: _openTerms,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                    ),
                                    child: Text(
                                      'Términos y Condiciones del Servicio',
                                      style: AppTypography.labelLarge.copyWith(
                                        color: AppColors.secondary,
                                        fontWeight: FontWeight.w700,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                ),
                                Text(
                                  ' *',
                                  style: AppTypography.labelLarge.copyWith(
                                    color: AppColors.error,
                                  ),
                                ),
                              ],
                            ),
                            subtitle: !_termsRead
                                ? const Text(
                                    'Abre el enlace para leerlos primero.',
                                  )
                                : null,
                            onChanged: !_termsRead
                                ? null
                                : (value) {
                                    setState(() => _accepted = value!);
                                    state.didChange(value);
                                  },
                          ),
                          if (state.hasError)
                            Text(
                              state.errorText!,
                              style: const TextStyle(color: AppColors.error),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (_operation.error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _operation.error!,
                  style: const TextStyle(color: AppColors.error),
                ),
                TextButton(
                  onPressed: _operation.busy ? null : _verify,
                  child: const Text('Ya recibí un código: verificar'),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _operation.busy || _picking ? null : _submit,
                child: Text(
                  _operation.busy
                      ? 'Enviando…'
                      : _submitted
                      ? 'Continuar con OTP'
                      : 'Crear mi Cuenta en ParkinGo',
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Puedes volver para cambiar tu correo o contraseña.',
                textAlign: TextAlign.center,
                style: AppTypography.captionSmall.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
