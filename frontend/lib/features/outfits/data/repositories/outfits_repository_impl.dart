import '../../domain/entities/outfit.dart';
import '../../domain/entities/outfit_history_page.dart';
import '../../domain/repositories/outfits_repository.dart';
import '../datasources/outfits_remote_datasource.dart';

class OutfitsRepositoryImpl implements OutfitsRepository {
  final OutfitsRemoteDataSource _remoteDataSource;

  OutfitsRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Outfit>> getRecommendations({String? mood, String? city, int count = 5}) async {
    final data = await _remoteDataSource.getRecommendations(mood: mood, city: city, count: count);
    return data.map((e) => Outfit.fromJson(e)).toList();
  }

  @override
  Future<OutfitHistoryResult> getHistory({int pageNumber = 1, int pageSize = 20}) async {
    final data = await _remoteDataSource.getHistory(pageNumber: pageNumber, pageSize: pageSize);
    return OutfitHistoryResult.fromJson(data);
  }

  @override
  Future<void> likeOutfit(String id) async {
    await _remoteDataSource.likeOutfit(id);
  }

  @override
  Future<void> dislikeOutfit(String id) async {
    await _remoteDataSource.dislikeOutfit(id);
  }
}
