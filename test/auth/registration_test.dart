import 'dart:async';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:parkingo_app/features/auth/domain/entities/registration.dart';
import 'package:parkingo_app/features/auth/domain/repositories/registration_repository.dart';
import 'package:parkingo_app/features/auth/data/repositories/http_registration_repository.dart';
import 'package:parkingo_app/features/auth/presentation/providers/auth_operation.dart';
import 'package:parkingo_app/features/auth/presentation/pages/registration_details_page.dart';
import 'package:parkingo_app/features/otp/presentation/pages/otp_verification_page.dart';
import 'package:parkingo_app/features/auth/presentation/widgets/terms_dialog.dart';

class FakeRegistration implements RegistrationRepository {
  int registers = 0, verifies = 0, resends = 0;
  RegistrationDetails? submitted;
  AuthFailure? verifyError;
  @override
  Future<void> register(RegistrationDetails d, RegistrationDocument? file) async { registers++; submitted = d; }
  @override
  Future<List<RegistrationTerm>> terms() async => [const RegistrationTerm('Condiciones vigentes', 'Contenido real de prueba.')];
  @override
  Future<void> verify(String email, String code) async { verifies++; if (verifyError != null) throw verifyError!; }
  @override
  Future<void> resend(String email) async { resends++; }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('validaciones y fuerza: contrato mínimo de 6 caracteres, OTP numérico', () {
    expect(RegistrationValidation.password('abcde'), isNotNull);
    expect(RegistrationValidation.password('abcdef'), isNull);
    expect(RegistrationValidation.email('hola@'), isNotNull);
    expect(RegistrationValidation.email('hola@example.com'), isNull);
    expect(RegistrationValidation.validOtp('123456'), isTrue);
    expect(RegistrationValidation.validOtp('12a456'), isFalse);
    expect(RegistrationValidation.passwordScore('LargaClave123!'), 100);
    expect(RegistrationDocument('a.txt', Uint8List(5)).error, isNotNull);
    expect(RegistrationDocument('a.pdf', Uint8List(10 * 1024 * 1024 + 1)).error, isNotNull);
  });

  test('envío duplicado bloqueado y error específico conservado', () async {
    final operation = AuthOperation(); final completer = Completer<void>();
    final first = operation.run(() => completer.future);
    expect(operation.busy, isTrue);
    expect(await operation.run(() async => fail('No debe enviar dos veces')), isFalse);
    completer.completeError(const AuthFailure('El CI ya está registrado'));
    expect(await first, isFalse);
    expect(operation.error, 'El CI ya está registrado'); expect(operation.busy, isFalse);
    operation.dispose();
  });

  test('repositorio conserva mensajes de validación en lista y errores de red', () async {
    final dio = Dio();
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      handler.reject(DioException(requestOptions: options, response: Response(
        requestOptions: options, statusCode: 400, data: {'message': ['CI obligatorio', 'Correo inválido']})));
    }));
    final repo = HttpRegistrationRepository(client: dio);
    await expectLater(repo.resend('a@example.com'), throwsA(isA<AuthFailure>().having((e) => e.message, 'mensaje', 'CI obligatorio\nCorreo inválido')));
    dio.interceptors.clear();
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) => handler.reject(
      DioException(requestOptions: options, type: DioExceptionType.connectionError))));
    await expectLater(repo.resend('a@example.com'), throwsA(isA<AuthFailure>().having((e) => e.message, 'mensaje', contains('conexión'))));
  });

  test('multipart usa document y rol exacto; no envía status', () async {
    final dio = Dio(); Object? payload;
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      payload = options.data;
      handler.resolve(Response(requestOptions: options, statusCode: 201, data: {'success': true}));
    }));
    await HttpRegistrationRepository(client: dio).register(const RegistrationDetails(
      email: 'a@example.com', password: 'abcdef', firstName: 'Ana', lastName: 'Pérez',
      ci: '12345', roleName: 'HOST', acceptedTerms: true), RegistrationDocument('respaldo.pdf', Uint8List.fromList([37,80,68,70])));
    final form = payload as FormData;
    expect(form.files.single.key, 'document');
    expect(form.files.single.value.contentType.toString(), 'application/pdf');
    expect(Map.fromEntries(form.fields)['roleName'], 'HOST');
    expect(Map.fromEntries(form.fields).containsKey('status'), isFalse);
  });

  testWidgets('paso 2 valida vacíos, muestra términos y registra datos reales', (tester) async {
    final repo = FakeRegistration();
    await tester.pumpWidget(MaterialApp(home: RegistrationDetailsPage(
      email: 'ana@example.com', password: 'abcdef', repository: repo)));
    final submit = find.text('Crear mi Cuenta en ParkinGo');
    await tester.ensureVisible(submit); await tester.tap(submit); await tester.pump();
    expect(repo.registers, 0);
    expect(find.text('Completa este campo.'), findsNWidgets(3));
    final fields = find.byType(TextFormField);
    for (final entry in [(0, 'Ana'), (1, 'Pérez'), (2, '1234567')]) {
      await tester.ensureVisible(fields.at(entry.$1)); await tester.enterText(fields.at(entry.$1), entry.$2);
    }
    final terms = find.text('Términos y Condiciones del Servicio');
    await tester.ensureVisible(terms); await tester.tap(terms); await tester.pumpAndSettle();
    expect(find.text('Condiciones vigentes'), findsOneWidget);
    await tester.tap(find.text('He leído los términos')); await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(CheckboxListTile)); await tester.tap(find.byType(CheckboxListTile)); await tester.pump();
    await tester.ensureVisible(submit); await tester.tap(submit); await tester.pumpAndSettle();
    expect(repo.registers, 1); expect(repo.submitted!.firstName, 'Ana');
    expect(repo.submitted!.ci, '1234567'); expect(repo.submitted!.acceptedTerms, isTrue);
    expect(find.byType(OtpVerificationPage), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('OTP incorrecto queda visible, reenvío espera 60 segundos', (tester) async {
    var now = DateTime(2026, 11, 6);
    final repo = FakeRegistration()..verifyError = const AuthFailure('Código incorrecto. Te quedan 4 intentos.');
    await tester.pumpWidget(MaterialApp(home: OtpVerificationPage(email: 'ana@example.com', repository: repo, now: () => now)));
    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.text('Verificar correo')); await tester.pumpAndSettle();
    expect(find.text('Código incorrecto. Te quedan 4 intentos.'), findsOneWidget);
    expect(repo.verifies, 1); expect(repo.resends, 0);
    now = now.add(const Duration(seconds: 61));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Reenviar código')); await tester.pumpAndSettle();
    expect(repo.resends, 1);
    expect(find.text('Nuevo código enviado. Usa el último correo recibido.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('pantallas a 320px, texto grande y teclado: sin overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 568); tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize); addTearDown(tester.view.resetDevicePixelRatio);
    final repo = FakeRegistration();
    for (final page in <Widget>[
      RegistrationDetailsPage(email: 'correo.muy.largo@example.com', password: 'abcdef', repository: repo),
      OtpVerificationPage(email: 'correo.muy.largo@example.com', repository: repo),
    ]) {
      await tester.pumpWidget(MaterialApp(builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.6), viewInsets: const EdgeInsets.only(bottom: 250)),
        child: child!), home: page));
      await tester.pumpAndSettle(); expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: TermsDialog(repository: repo))));
    await tester.pumpAndSettle(); expect(tester.takeException(), isNull);
  });
}
