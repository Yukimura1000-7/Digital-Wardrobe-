import 'package:hive/hive.dart';
import '../../../../core/auth/auth_state_notifier.dart';
import '../../domain/entities/auth_response.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final Box _box;
  final AuthStateNotifier _authNotifier;

  AuthRepositoryImpl(this._remoteDataSource, this._box, this._authNotifier);

  @override
  Future<AuthResponse> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? city,
  }) async {
    final data = await _remoteDataSource.register(
      email: email,
      password: password,
      firstName: firstName,
      lastName: lastName,
      city: city,
    );
    final response = AuthResponse.fromJson(data);
    await _saveTokens(response);
    return response;
  }

  @override
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final data = await _remoteDataSource.login(email: email, password: password);
    final response = AuthResponse.fromJson(data);
    await _saveTokens(response);
    return response;
  }

  @override
  Future<String> requestPasswordResetCode({required String email}) async {
    return _remoteDataSource.requestPasswordResetCode(email: email);
  }

  @override
  Future<void> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await _remoteDataSource.confirmPasswordReset(
      email: email,
      code: code,
      newPassword: newPassword,
    );
  }

  @override
  Future<void> logout() async {
    await _box.delete('access_token');
    await _box.delete('refresh_token');
    _authNotifier.setAuthenticated(false);
  }

  @override
  Future<void> restoreSession() async {
    final accessToken = _box.get('access_token');
    final refreshToken = _box.get('refresh_token');
    final hasAccessToken = accessToken is String && accessToken.isNotEmpty;
    final hasRefreshToken = refreshToken is String && refreshToken.isNotEmpty;
    _authNotifier.setAuthenticated(hasAccessToken || hasRefreshToken);
  }

  @override
  Future<bool> isAuthenticated() async {
    final accessToken = _box.get('access_token');
    final refreshToken = _box.get('refresh_token');
    return (accessToken is String && accessToken.isNotEmpty) ||
        (refreshToken is String && refreshToken.isNotEmpty);
  }

  Future<void> _saveTokens(AuthResponse response) async {
    await _box.put('access_token', response.accessToken);
    await _box.put('refresh_token', response.refreshToken);
    _authNotifier.setAuthenticated(true);
  }
}
