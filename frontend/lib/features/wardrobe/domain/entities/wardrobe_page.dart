import 'clothing_item.dart';

class WardrobePageResult {
  final List<ClothingItem> items;
  final int pageNumber;
  final int totalCount;
  final bool hasNextPage;

  const WardrobePageResult({
    required this.items,
    required this.pageNumber,
    required this.totalCount,
    required this.hasNextPage,
  });
}
