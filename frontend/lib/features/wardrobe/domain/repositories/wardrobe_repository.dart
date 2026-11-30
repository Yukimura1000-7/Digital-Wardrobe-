import '../entities/clothing_item.dart';
import '../entities/clothing_photo_analysis.dart';
import '../entities/wardrobe_page.dart';

abstract class WardrobeRepository {
  Future<WardrobePageResult> getWardrobe({
    String? category,
    String? season,
    String? style,
    String? color,
    String? searchTerm,
    bool? isFavorite,
    int pageNumber = 1,
    int pageSize = 20,
  });

  Future<ClothingPhotoAnalysis?> analyzePhoto({
    required List<int> bytes,
    required String fileName,
  });

  Future<ClothingItem> getItem(String id);
  Future<ClothingItem> addItem(ClothingItem item);
  Future<ClothingItem> updateItem(String id, ClothingItem item);
  Future<void> deleteItem(String id);
  Future<ClothingItem> uploadPhoto(
    String id, {
    String? filePath,
    List<int>? fileBytes,
    String? fileName,
  });
}
