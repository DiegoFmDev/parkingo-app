import '../entities/registration.dart';

abstract class RegistrationRepository {
  Future<void> register(
    RegistrationDetails details,
    RegistrationDocument? document,
  );
  Future<List<RegistrationTerm>> terms();
  Future<void> verify(String email, String code);
  Future<void> resend(String email);
}
