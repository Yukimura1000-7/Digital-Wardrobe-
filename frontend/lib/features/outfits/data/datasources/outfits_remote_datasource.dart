import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';

class OutfitsRemoteDataSource {
  final Dio _dio;

  OutfitsRemoteDataSource(this._dio);

  Future<List<dynamic>> getRecommendations({String? mood, String? city, int count = 5}) async {
    final response = await _dio.post(
      ApiConstants.outfitsRecommend,
      data: {
        if (mood != null) 'mood': mood,
        if (city != null) 'city': city,
        'count': count,
      },
      options: Options(
        // Recommendation generation may include external weather call.
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 45),
      ),
    );
    return response.data;
  }

  Future<Map<String, dynamic>> getHistory({int pageNumber = 1, int pageSize = 20}) async {
    final response = await _dio.get(ApiConstants.outfitsHistory, queryParameters: {
      'pageNumber': pageNumber,
      'pageSize': pageSize,
    });
    return response.data;
  }

  Future<void> likeOutfit(String id) async {
    await _dio.post('${ApiConstants.outfits}/$id/like');
  }

  Future<void> dislikeOutfit(String id) async {
    await _dio.post('${ApiConstants.outfits}/$id/dislike');
  }
}
