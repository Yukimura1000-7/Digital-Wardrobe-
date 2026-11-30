import 'package:equatable/equatable.dart';
import '../../../wardrobe/domain/entities/clothing_item.dart';

class Outfit extends Equatable {
  final String id;
  final String? name;
  final double score;
  final bool isLiked;
  final bool isDisliked;
  final DateTime? wornAt;
  final String? weatherInfo;
  final List<ClothingItem> items;
  final DateTime createdAt;

  const Outfit({
    required this.id,
    this.name,
    required this.score,
    this.isLiked = false,
    this.isDisliked = false,
    this.wornAt,
    this.weatherInfo,
    this.items = const [],
    required this.createdAt,
  });

  factory Outfit.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic value) {
      if (value is String && value.isNotEmpty) return DateTime.parse(value);
      return DateTime.now();
    }

    final rawItems = json['items'] as List? ?? [];
    return Outfit(
      id: (json['id'] ?? '').toString(),
      name: json['name'],
      score: ((json['score'] as num?) ?? 0).toDouble(),
      isLiked: json['isLiked'] ?? false,
      isDisliked: json['isDisliked'] ?? false,
      wornAt: json['wornAt'] != null ? DateTime.tryParse(json['wornAt'].toString()) : null,
      weatherInfo: json['weatherInfo'],
      items: rawItems
          .whereType<Map>()
          .map((e) => ClothingItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      createdAt: parseDate(json['createdAt']),
    );
  }

  @override
  List<Object?> get props => [id, score, isLiked, isDisliked];
}
