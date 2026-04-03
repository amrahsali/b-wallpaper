class WallpaperModel {
  final String id;
  final String imageUrl;
  final String prompt;
  final String style;
  final DateTime createdAt;
  bool isFavorite;

  WallpaperModel({
    required this.id,
    required this.imageUrl,
    required this.prompt,
    required this.style,
    required this.createdAt,
    this.isFavorite = false,
  });

  bool get isLocal => !imageUrl.startsWith('http');
}
