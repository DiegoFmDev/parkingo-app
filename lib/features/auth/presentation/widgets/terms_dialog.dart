import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/registration.dart';
import '../../domain/repositories/registration_repository.dart';

class TermsDialog extends StatefulWidget {
  final RegistrationRepository repository;
  const TermsDialog({super.key, required this.repository});
  @override
  State<TermsDialog> createState() => _TermsDialogState();
}

class _TermsDialogState extends State<TermsDialog> {
  late Future<List<RegistrationTerm>> _terms;
  @override
  void initState() {
    super.initState();
    _terms = widget.repository.terms();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: AppColors.surfaceContainerLowest,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    titleTextStyle: AppTypography.headlineMedium.copyWith(
      color: AppColors.onSurface,
    ),
    contentTextStyle: AppTypography.bodyMedium.copyWith(
      color: AppColors.onSurfaceVariant,
    ),
    title: const Text('Términos y condiciones'),
    content: SizedBox(
      width: 480,
      child: FutureBuilder<List<RegistrationTerm>>(
        future: _terms,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError) {
            final error = snapshot.error;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  error is AuthFailure
                      ? error.message
                      : 'No se pudieron cargar los términos.',
                ),
                TextButton(
                  onPressed: () =>
                      setState(() => _terms = widget.repository.terms()),
                  child: const Text('Reintentar'),
                ),
              ],
            );
          }
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final term in snapshot.data!) ...[
                  Text(
                    term.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(term.content),
                  const SizedBox(height: 20),
                ],
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('He leído los términos'),
                ),
              ],
            ),
          );
        },
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: const Text('Cerrar'),
      ),
    ],
  );
}
