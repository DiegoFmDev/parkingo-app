import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/config/api_config.dart';

class AuthRemoteDataSource {
  final Dio _dio;
  AuthRemoteDataSource({Dio? client}) : _dio = client ?? DioClient().dio;

  Future<Response> register(Object data) async {
    return await _dio.post(ApiConfig.register, data: data);
  }

  Future<Response> terms() => _dio.get('/configuracion/terminos-condiciones');

  Future<Response> login(Map<String, dynamic> data) async {
    return await _dio.post(ApiConfig.login, data: data);
  }

  Future<Response> verifyOtp(String email, String code) async {
    return await _dio.post(
      ApiConfig.verifyOtp,
      data: {
        'email': email,
        'code': code,
      },
    );
  }

  Future<Response> resendOtp(String email) async {
    return await _dio.post(
      ApiConfig.resendOtp,
      data: {'email': email},
    );
  }
}