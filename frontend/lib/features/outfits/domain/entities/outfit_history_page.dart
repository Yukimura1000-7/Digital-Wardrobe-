import 'outfit.dart';

class OutfitHistoryResult {
  final List<Outfit> items;
  final int pageNumber;
  final int totalPages;
  final int totalCount;
  final bool hasNextPage;

  const OutfitHistoryResult({
    required this.items,
    required this.pageNumber,
    required this.totalPages,
    required this.totalCount,
    required this.hasNextPage,
  });

  static T _read<T>(Map<String, dynamic> json, String camel, String pascal) {
    return (json[camel] ?? json[pascal]) as T;
  }

  factory OutfitHistoryResult.fromJson(Map<String, dynamic> json) {
    final rawItems = (_read<List<dynamic>>(json, 'items', 'Items'));
    return OutfitHistoryResult(
      items: rawItems.map((e) => Outfit.fromJson(e as Map<String, dynamic>)).toList(),
      pageNumber: _read<int>(json, 'pageNumber', 'PageNumber'),
      totalPages: _read<int>(json, 'totalPages', 'TotalPages'),
      totalCount: _read<int>(json, 'totalCount', 'TotalCount'),
      hasNextPage: _read<bool>(json, 'hasNextPage', 'HasNextPage'),
    );
  }
}

