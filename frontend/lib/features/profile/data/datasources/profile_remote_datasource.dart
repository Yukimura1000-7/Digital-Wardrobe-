import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';

class ProfileRemoteDataSource {
  final Dio _dio;

  ProfileRemoteDataSource(this._dio);

  Future<Map<String, dynamic>> getProfile() async {
    final response = await _dio.get(ApiConstants.profile);
    return response.data;
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final response = await _dio.put(ApiConstants.profile, data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> updateStyleProfile(Map<String, dynamic> data) async {
    final response = await _dio.put(ApiConstants.profileStyle, data: data);
    return response.data;
  }
}
