import 'original_image_model.dart';

class DownloadedFaceModel {
  final String id;
  final String faceUrl;
  final String? originalId;
  final int? fileSize;
  final OriginalImageModel? original;
  final DateTime createdAt;

  DownloadedFaceModel({
    required this.id,
    required this.faceUrl,
    this.originalId,
    this.fileSize,
    this.original,
    required this.createdAt,
  });

  factory DownloadedFaceModel.fromJson(Map<String, dynamic> json) {
    return DownloadedFaceModel(
      id: json['id'] ?? '',
      faceUrl: json['faceUrl'] ?? '',
      originalId: json['originalId'],
      fileSize: json['fileSize'],
      original: json['original'] != null
          ? OriginalImageModel.fromJson(json['original'])
          : null,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'faceUrl': faceUrl,
      'originalId': originalId,
      'fileSize': fileSize,
      'original': original?.toJson(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
