import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';

class WardrobeRemoteDataSource {
  final Dio _dio;

  WardrobeRemoteDataSource(this._dio);

  Future<Map<String, dynamic>> getWardrobe({
    String? category,
    String? season,
    String? style,
    String? color,
    String? searchTerm,
    bool? isFavorite,
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    final response = await _dio.get(ApiConstants.wardrobe, queryParameters: {
      if (category != null) 'category': category,
      if (season != null) 'season': season,
      if (style != null) 'style': style,
      if (color != null) 'color': color,
      if (searchTerm != null) 'searchTerm': searchTerm,
      if (isFavorite != null) 'isFavorite': isFavorite,
      'pageNumber': pageNumber,
      'pageSize': pageSize,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> getItem(String id) async {
    final response = await _dio.get('${ApiConstants.wardrobe}/$id');
    return response.data;
  }

  Future<Map<String, dynamic>> analyzePhoto({
    required List<int> bytes,
    required String fileName,
  }) async {
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: fileName),
    });
    final response = await _dio.post(
      '${ApiConstants.wardrobe}/analyze-photo',
      data: formData,
    );
    return response.data;
  }

  Future<Map<String, dynamic>> addItem(Map<String, dynamic> data) async {
    final response = await _dio.post(ApiConstants.wardrobe, data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> updateItem(String id, Map<String, dynamic> data) async {
    final response = await _dio.put('${ApiConstants.wardrobe}/$id', data: data);
    return response.data;
  }

  Future<void> deleteItem(String id) async {
    await _dio.delete('${ApiConstants.wardrobe}/$id');
  }

  Future<Map<String, dynamic>> uploadPhoto(
    String id, {
    String? filePath,
    List<int>? fileBytes,
    String? fileName,
  }) async {
    final MultipartFile file;
    if (fileBytes != null) {
      file = MultipartFile.fromBytes(fileBytes, filename: fileName ?? 'image.jpg');
    } else if (filePath != null) {
      file = await MultipartFile.fromFile(filePath);
    } else {
      throw ArgumentError('Either filePath or fileBytes must be provided');
    }

    final formData = FormData.fromMap({
      'file': file,
    });
    final response = await _dio.post(
      '${ApiConstants.wardrobe}/$id/photo',
      data: formData,
    );
    return response.data;
  }
}
