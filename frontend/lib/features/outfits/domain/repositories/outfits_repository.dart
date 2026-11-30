import '../entities/outfit_history_page.dart';
import '../entities/outfit.dart';

abstract class OutfitsRepository {
  Future<List<Outfit>> getRecommendations({String? mood, String? city, int count = 5});
  Future<OutfitHistoryResult> getHistory({int pageNumber = 1, int pageSize = 20});
  Future<void> likeOutfit(String id);
  Future<void> dislikeOutfit(String id);
}
