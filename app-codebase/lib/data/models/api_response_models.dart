import 'cartoon_image_model.dart';
import 'downloaded_face_model.dart';
import 'original_image_model.dart';
import 'pagination_model.dart';

class UploadResponse {
  final bool success;
  final OriginalImageModel original;
  final CartoonImageModel cartoon;

  UploadResponse({
    required this.success,
    required this.original,
    required this.cartoon,
  });

  factory UploadResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? {};
    return UploadResponse(
      success: json['success'] ?? false,
      original: OriginalImageModel.fromJson(data['original'] ?? {}),
      cartoon: CartoonImageModel.fromJson(data['cartoon'] ?? {}),
    );
  }
}

class RegenerateResponse {
  final bool success;
  final OriginalImageModel original;
  final List<CartoonImageModel> cartoons;
  final int count;

  RegenerateResponse({
    required this.success,
    required this.original,
    required this.cartoons,
    required this.count,
  });

  factory RegenerateResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? {};
    return RegenerateResponse(
      success: json['success'] ?? false,
      original: OriginalImageModel.fromJson(data['original'] ?? {}),
      cartoons: (data['cartoons'] as List<dynamic>?)
              ?.map((e) => CartoonImageModel.fromJson(e))
              .toList() ??
          [],
      count: data['count'] ?? 0,
    );
  }
}

class DownloadResponse {
  final bool success;
  final DownloadedFaceModel downloadedFace;

  DownloadResponse({
    required this.success,
    required this.downloadedFace,
  });

  factory DownloadResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? {};
    return DownloadResponse(
      success: json['success'] ?? false,
      downloadedFace: DownloadedFaceModel.fromJson(data['downloadedFace'] ?? {}),
    );
  }
}

class OriginalsResponse {
  final bool success;
  final List<OriginalImageModel> originals;
  final int count;

  OriginalsResponse({
    required this.success,
    required this.originals,
    required this.count,
  });

  factory OriginalsResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? {};
    return OriginalsResponse(
      success: json['success'] ?? false,
      originals: (data['originals'] as List<dynamic>?)
              ?.map((e) => OriginalImageModel.fromJson(e))
              .toList() ??
          [],
      count: data['count'] ?? 0,
    );
  }
}

class DownloadedFacesResponse {
  final bool success;
  final List<DownloadedFaceModel> downloadedFaces;
  final PaginationModel pagination;

  DownloadedFacesResponse({
    required this.success,
    required this.downloadedFaces,
    required this.pagination,
  });

  factory DownloadedFacesResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? {};
    return DownloadedFacesResponse(
      success: json['success'] ?? false,
      downloadedFaces: (data['downloadedFaces'] as List<dynamic>?)
              ?.map((e) => DownloadedFaceModel.fromJson(e))
              .toList() ??
          [],
      pagination: PaginationModel.fromJson(data['pagination'] ?? {}),
    );
  }
}

class ApiError {
  final String message;
  final int? statusCode;

  ApiError({
    required this.message,
    this.statusCode,
  });

  factory ApiError.fromJson(Map<String, dynamic> json) {
    return ApiError(
      message: json['message'] ?? json['error'] ?? 'Unknown error occurred',
      statusCode: json['statusCode'],
    );
  }

  @override
  String toString() => message;
}
