class Photo {
  final int id;
  final String title;
  final String? description;
  final String imageUrl;
  final String imagePath;
  final DateTime createdAt;

  Photo({
    required this.id,
    required this.title,
    this.description, // tidak perlu required karena String? (boleh null)
    required this.imageUrl,
    required this.imagePath,
    required this.createdAt,
  });
}