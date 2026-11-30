import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';

class WeatherRemoteDataSource {
  final Dio _dio;

  WeatherRemoteDataSource(this._dio);

  Future<Map<String, dynamic>?> getCurrentWeather(String city) async {
    try {
      final response = await _dio.get('${ApiConstants.weather}/${Uri.encodeComponent(city.trim())}');
      return response.data;
    } catch (_) {
      return null;
    }
  }
}
