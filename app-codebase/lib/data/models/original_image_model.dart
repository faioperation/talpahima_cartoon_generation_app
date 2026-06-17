class OriginalImageModel {
  final String id;
  final String imageUrl;
  final int? fileSize;
  final DateTime createdAt;

  OriginalImageModel({
    required this.id,
    required this.imageUrl,
    this.fileSize,
    required this.createdAt,
  });

  factory OriginalImageModel.fromJson(Map<String, dynamic> json) {
    return OriginalImageModel(
      id: json['id'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      fileSize: json['fileSize'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'imageUrl': imageUrl,
      'fileSize': fileSize,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
