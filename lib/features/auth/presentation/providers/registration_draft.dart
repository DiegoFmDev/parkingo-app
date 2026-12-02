import '../../domain/entities/registration.dart';

/// Borrador en memoria: permite volver al paso 1 sin perder datos.
/// Nunca contiene contraseña ni se escribe en disco.
class RegistrationDraft {
  String firstName = '', lastName = '', ci = '', phone = '', role = 'DRIVER';
  String? gender, submittedEmail;
  DateTime? birthDate;
  RegistrationDocument? document;
  bool termsRead = false, accepted = false;
}
