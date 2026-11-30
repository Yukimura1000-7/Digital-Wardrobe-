import '../entities/auth_response.dart';

abstract class AuthRepository {
  Future<AuthResponse> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? city,
  });

  Future<AuthResponse> login({
    required String email,
    required String password,
  });

  Future<String> requestPasswordResetCode({required String email});
  Future<void> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  });

  Future<void> logout();
  Future<void> restoreSession();
  Future<bool> isAuthenticated();
}
