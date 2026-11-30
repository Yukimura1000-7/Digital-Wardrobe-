import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';

class AuthRemoteDataSource {
  final Dio _dio;

  AuthRemoteDataSource(this._dio);

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? city,
  }) async {
    final response = await _dio.post(ApiConstants.authRegister, data: {
      'email': email,
      'password': password,
      'firstName': firstName,
      'lastName': lastName,
      'city': city,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post(ApiConstants.authLogin, data: {
      'email': email,
      'password': password,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> refreshToken(String token) async {
    final response = await _dio.post(ApiConstants.authRefresh, data: {
      'token': token,
    });
    return response.data;
  }

  Future<String> requestPasswordResetCode({required String email}) async {
    final response = await _dio.post(
      ApiConstants.authPasswordResetRequest,
      data: {'email': email},
    );
    return (response.data['code'] ?? '').toString();
  }

  Future<void> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await _dio.post(
      ApiConstants.authPasswordResetConfirm,
      data: {
        'email': email,
        'code': code,
        'newPassword': newPassword,
      },
    );
  }
}
