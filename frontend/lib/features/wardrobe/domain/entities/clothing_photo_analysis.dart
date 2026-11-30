class ClothingPhotoAnalysis {
  final String? category;
  final String? color;
  final String? style;
  final String? pattern;
  final String? material;
  final String? season;
  final String? itemType;
  final double confidence;
  final bool recognized;
  final List<String> tags;

  const ClothingPhotoAnalysis({
    this.category,
    this.color,
    this.style,
    this.pattern,
    this.material,
    this.season,
    this.itemType,
    this.confidence = 0,
    this.recognized = false,
    this.tags = const [],
  });

  factory ClothingPhotoAnalysis.fromJson(Map<String, dynamic> json) {
    return ClothingPhotoAnalysis(
      category: json['category']?.toString(),
      color: json['color']?.toString(),
      style: json['style']?.toString(),
      pattern: json['pattern']?.toString(),
      material: json['material']?.toString(),
      season: json['season']?.toString(),
      itemType: json['itemType']?.toString(),
      confidence: ((json['confidence'] as num?) ?? 0).toDouble(),
      recognized: json['recognized'] == true,
      tags: (json['tags'] as List?)?.map((e) => e.toString()).toList() ?? const [],
    );
  }
}
