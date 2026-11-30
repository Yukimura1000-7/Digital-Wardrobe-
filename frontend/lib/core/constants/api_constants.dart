import 'package:flutter/foundation.dart';

class ApiConstants {
  // Override at build time:
  // flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5001/api/v1
  static const String _overrideBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_overrideBaseUrl.isNotEmpty) return _overrideBaseUrl;

    if (kIsWeb) return 'http://localhost:5001/api/v1';

    // The Android emulator reaches the host machine through 10.0.2.2.
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5001/api/v1';
    }

    return 'http://localhost:5001/api/v1';
  }

  static const String authRegister = '/auth/register';
  static const String authLogin = '/auth/login';
  static const String authRefresh = '/auth/refresh';
  static const String authPasswordResetRequest = '/auth/password-reset/request';
  static const String authPasswordResetConfirm = '/auth/password-reset/confirm';
  static const String wardrobe = '/wardrobe';
  static const String outfits = '/outfits';
  static const String outfitsRecommend = '/outfits/recommend';
  static const String outfitsHistory = '/outfits/history';
  static const String weather = '/weather';
  static const String profile = '/profile';
  static const String profileStyle = '/profile/style';
}
