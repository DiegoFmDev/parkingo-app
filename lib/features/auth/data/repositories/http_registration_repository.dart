import 'package:dio/dio.dart';
import '../datasources/auth_remote_datasource.dart';
import '../../domain/entities/registration.dart';
import '../../domain/repositories/registration_repository.dart';
import '../models/register_request.dart';

class HttpRegistrationRepository implements RegistrationRepository {
  final AuthRemoteDataSource source;
  HttpRegistrationRepository({Dio? client}) : source = AuthRemoteDataSource(client: client);

  Future<T> _request<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (error) {
      final body = error.response?.data;
      final message = body is Map ? body['message'] : null;
      if (error.response != null && (error.response!.statusCode ?? 500) < 500) {
        if (message is List) {
          throw AuthFailure(message.whereType<String>().join('\n'));
        }
        if (message is String) throw AuthFailure(message);
      }
      throw AuthFailure(
        error.response == null
            ? 'No pudimos conectar. Revisa tu conexión y vuelve a intentarlo. Si ya recibiste un código, continúa con la verificación.'
            : 'El servicio no pudo completar la solicitud. Inténtalo nuevamente; si recibiste un código, puedes verificarlo.',
      );
    }
  }

  Future<LoginSession> login(String email, String password) => _request(() async {
    final response = await source.login({'email': email, 'password': password});
    final body = response.data;
    final data = body is Map ? body['data'] : null;
    final token = data is Map ? data['token'] : null;
    final user = data is Map ? data['user'] : null;
    final role = user is Map ? user['role'] : null;
    if (token is! String || token.isEmpty || role is! String || role.isEmpty) {
      throw const AuthFailure('El servidor devolvió una sesión incompleta. Inténtalo nuevamente.');
    }
    return LoginSession(token, role);
  });

  @override
  Future<void> register(
    RegistrationDetails details,
    RegistrationDocument? document,
  ) => _request(() async {
    final data = RegisterRequest(
      email: details.email,
      password: details.password,
      firstName: details.firstName,
      lastName: details.lastName,
      ci: details.ci,
      roleName: details.roleName,
      acceptedTerms: details.acceptedTerms,
      gender: details.gender,
      birthDate: details.birthDate,
      phone: details.phone,
    ).toJson();
    if (details.roleName != 'DRIVER' && document == null) {
      throw const AuthFailure('Adjunta el PDF de respaldo para este rol.');
    }
    if (document?.error != null) throw AuthFailure(document!.error!);
    final Object payload;
    if (document != null && details.roleName != 'DRIVER') {
      payload = FormData.fromMap({
        ...data,
        'document': MultipartFile.fromBytes(
          document.bytes,
          filename: document.name,
          contentType: DioMediaType('application', 'pdf'),
        ),
      });
    } else {
      payload = data;
    }
    await source.register(payload);
  });

  @override
  Future<List<RegistrationTerm>> terms() => _request(() async {
    final response = await source.terms();
    final body = response.data;
    final items = body is List
        ? body
        : body is Map
        ? body['data']
        : null;
    if (items is! List || items.isEmpty) {
      throw const AuthFailure(
        'No hay términos disponibles. Inténtalo más tarde.',
      );
    }
    final rows = items
        .whereType<Map>()
        .where((row) => row['isActive'] != false)
        .toList();
    rows.sort(
      (a, b) =>
          ((a['order'] as num?) ?? 0).compareTo((b['order'] as num?) ?? 0),
    );
    if (rows.isEmpty ||
        rows.any(
          (row) => row['title'] is! String || row['content'] is! String,
        )) {
      throw const AuthFailure(
        'No se pudieron leer los términos. Inténtalo más tarde.',
      );
    }
    return rows
        .map(
          (row) => RegistrationTerm(
            row['title'] as String,
            row['content'] as String,
          ),
        )
        .toList();
  });

  @override
  Future<void> verify(String email, String code) => _request(() async {
    if (!RegistrationValidation.validOtp(code)) {
      throw const AuthFailure('Introduce los 6 dígitos del código.');
    }
    await source.verifyOtp(email, code);
    // Este endpoint verifica el correo. La sesión se inicia con contraseña en login.
  });

  @override
  Future<void> resend(String email) => _request(() async {
    await source.resendOtp(email);
  });
}
