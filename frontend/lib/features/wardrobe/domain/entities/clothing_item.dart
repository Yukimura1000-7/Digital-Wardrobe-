import 'package:equatable/equatable.dart';

class ClothingItem extends Equatable {
  final String id;
  final String name;
  final String? brand;
  final String category;
  final String season;
  final String style;
  final String color;
  final String pattern;
  final String material;
  final String? imageUrl;
  final String? notes;
  final bool isFavorite;
  final List<String> tags;
  final DateTime? lastWornAt;
  final int wearCount;
  final DateTime createdAt;

  const ClothingItem({
    required this.id,
    required this.name,
    this.brand,
    required this.category,
    required this.season,
    required this.style,
    required this.color,
    required this.pattern,
    required this.material,
    this.imageUrl,
    this.notes,
    this.isFavorite = false,
    this.tags = const [],
    this.lastWornAt,
    this.wearCount = 0,
    required this.createdAt,
  });

  factory ClothingItem.fromJson(Map<String, dynamic> json) {
    return ClothingItem(
      id: json['id'],
      name: json['name'],
      brand: json['brand'],
      category: json['category'],
      season: json['season'],
      style: json['style'],
      color: json['color'],
      pattern: json['pattern'],
      material: json['material'],
      imageUrl: json['imageUrl'],
      notes: json['notes'],
      isFavorite: json['isFavorite'] ?? false,
      tags: (json['tags'] as List?)?.cast<String>() ?? [],
      lastWornAt: json['lastWornAt'] != null ? DateTime.parse(json['lastWornAt']) : null,
      wearCount: json['wearCount'] ?? 0,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'brand': brand,
        'category': category,
        'season': season,
        'style': style,
        'color': color,
        'pattern': pattern,
        'material': material,
        'notes': notes,
        'tags': tags,
      };

  @override
  List<Object?> get props => [id, name, category, color];
}
