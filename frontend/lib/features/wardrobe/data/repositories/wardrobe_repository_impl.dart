import '../../../../core/constants/api_constants.dart';
import '../../domain/entities/clothing_item.dart';
import '../../domain/entities/clothing_photo_analysis.dart';
import '../../domain/entities/wardrobe_page.dart';
import '../../domain/repositories/wardrobe_repository.dart';
import '../datasources/wardrobe_remote_datasource.dart';

class WardrobeRepositoryImpl implements WardrobeRepository {
  final WardrobeRemoteDataSource _remoteDataSource;
  String get _apiOrigin {
    final baseUrl = ApiConstants.baseUrl;
    final apiIndex = baseUrl.indexOf('/api/');
    return (apiIndex == -1 ? baseUrl : baseUrl.substring(0, apiIndex))
        .replaceFirst(RegExp(r'/+$'), '');
  }

  WardrobeRepositoryImpl(this._remoteDataSource);

  @override
  Future<WardrobePageResult> getWardrobe({
    String? category,
    String? season,
    String? style,
    String? color,
    String? searchTerm,
    bool? isFavorite,
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    final data = await _remoteDataSource.getWardrobe(
      category: category,
      season: season,
      style: style,
      color: color,
      searchTerm: searchTerm,
      isFavorite: isFavorite,
      pageNumber: pageNumber,
      pageSize: pageSize,
    );
    final rawItems = data['items'] as List? ?? [];
    final totalPages = (data['totalPages'] as num?)?.toInt() ?? pageNumber;
    final resolvedPageNumber = (data['pageNumber'] as num?)?.toInt() ?? pageNumber;
    final hasNextPage = data['hasNextPage'] as bool? ?? resolvedPageNumber < totalPages;

    return WardrobePageResult(
      items: rawItems
          .whereType<Map>()
          .map((e) => ClothingItem.fromJson(
                _withAbsoluteImageUrl(Map<String, dynamic>.from(e)),
              ))
          .toList(),
      pageNumber: resolvedPageNumber,
      totalCount: (data['totalCount'] as num?)?.toInt() ?? rawItems.length,
      hasNextPage: hasNextPage,
    );
  }

  @override
  Future<ClothingPhotoAnalysis?> analyzePhoto({
    required List<int> bytes,
    required String fileName,
  }) async {
    final data = await _remoteDataSource.analyzePhoto(bytes: bytes, fileName: fileName);
    final analysis = ClothingPhotoAnalysis.fromJson(data);
    return analysis.recognized ? analysis : null;
  }

  @override
  Future<ClothingItem> getItem(String id) async {
    final data = await _remoteDataSource.getItem(id);
    return ClothingItem.fromJson(_withAbsoluteImageUrl((data['value'] ?? data) as Map<String, dynamic>));
  }

  @override
  Future<ClothingItem> addItem(ClothingItem item) async {
    final data = await _remoteDataSource.addItem(item.toJson());
    return ClothingItem.fromJson(_withAbsoluteImageUrl((data['value'] ?? data) as Map<String, dynamic>));
  }

  @override
  Future<ClothingItem> updateItem(String id, ClothingItem item) async {
    final data = await _remoteDataSource.updateItem(id, item.toJson());
    return ClothingItem.fromJson(_withAbsoluteImageUrl((data['value'] ?? data) as Map<String, dynamic>));
  }

  @override
  Future<void> deleteItem(String id) async {
    await _remoteDataSource.deleteItem(id);
  }

  @override
  Future<ClothingItem> uploadPhoto(
    String id, {
    String? filePath,
    List<int>? fileBytes,
    String? fileName,
  }) async {
    final data = await _remoteDataSource.uploadPhoto(
      id,
      filePath: filePath,
      fileBytes: fileBytes,
      fileName: fileName,
    );
    return ClothingItem.fromJson(_withAbsoluteImageUrl((data['value'] ?? data) as Map<String, dynamic>));
  }

  Map<String, dynamic> _withAbsoluteImageUrl(Map<String, dynamic> raw) {
    final map = Map<String, dynamic>.from(raw);
    final imageUrl = map['imageUrl']?.toString();
    if (imageUrl == null || imageUrl.isEmpty) return map;
    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) return map;

    final normalized = imageUrl.startsWith('/uploads/')
        ? imageUrl
        : imageUrl.startsWith('uploads/')
            ? '/$imageUrl'
            : '/uploads/$imageUrl';
    map['imageUrl'] = '$_apiOrigin$normalized';
    return map;
  }
}
