import 'dart:typed_data';

class RegistrationDetails {
  final String email, password, firstName, lastName, ci, roleName;
  final String? gender, birthDate, phone;
  final bool acceptedTerms;
  const RegistrationDetails({
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
    required this.ci,
    required this.roleName,
    required this.acceptedTerms,
    this.gender,
    this.birthDate,
    this.phone,
  });
}

class RegistrationDocument {
  final String name;
  final Uint8List bytes;
  const RegistrationDocument(this.name, this.bytes);
  String? get error => !name.toLowerCase().endsWith('.pdf')
      ? 'Selecciona un documento PDF.'
      : bytes.isEmpty || bytes.length > 10 * 1024 * 1024
      ? 'El PDF debe contener datos y pesar como máximo 10 MB.'
      : null;
}

class RegistrationTerm {
  final String title, content;
  const RegistrationTerm(this.title, this.content);
}

class AuthFailure implements Exception {
  final String message;
  const AuthFailure(this.message);
}

class RegistrationValidation {
  static String? email(String value) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim())
      ? null
      : 'Escribe un correo válido, por ejemplo nombre@correo.com.';
  static String? password(String value) => value.runes.length >= 6
      ? null
      : 'La contraseña debe tener al menos 6 caracteres.';
  static int passwordScore(String value) =>
      (value.length >= 6 ? 25 : 0) +
      (value.length >= 10 ? 25 : 0) +
      (RegExp('[A-Z]').hasMatch(value) ? 20 : 0) +
      (RegExp('[0-9]').hasMatch(value) ? 15 : 0) +
      (RegExp(r'[^A-Za-z0-9]').hasMatch(value) ? 15 : 0);
  static String? requiredText(String? value) =>
      value == null || value.trim().isEmpty ? 'Completa este campo.' : null;
  static bool validOtp(String code) => RegExp(r'^\d{6}$').hasMatch(code);
}

class LoginSession {
  final String token, role;
  const LoginSession(this.token, this.role);
}
