import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:cartoon_app/app/constant/api_constants.dart';
import 'package:cartoon_app/data/models/api_response_models.dart';
import 'package:cartoon_app/features/utils/storage_services.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal() {
    _initDio();
  }

  late Dio _dio;

  void _initDio() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: Duration(seconds: ApiConstants.connectionTimeout),
      receiveTimeout: Duration(seconds: ApiConstants.uploadTimeout),
      sendTimeout: Duration(seconds: ApiConstants.uploadTimeout),
      headers: {
        'Accept': 'application/json',
      },
    ));

    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (obj) => debugPrint(obj.toString()),
    ));
  }

  Future<String> _getDeviceId() async {
    return await UserStorage.getOrCreateUserId();
  }


  Future<UploadResponse> uploadImage(String imagePath) async {
    try {
      final deviceId = await _getDeviceId();
      
      debugPrint('🚀 Starting upload for: $imagePath');
      debugPrint('📤 Uploading image to: ${ApiConstants.baseUrl}${ApiConstants.uploadEndpoint}');
      debugPrint('📤 Device ID: $deviceId');
      
      final file = File(imagePath);
      if (!await file.exists()) {
        throw Exception('File not found: $imagePath');
      }
      
      final fileSize = await file.length();
      debugPrint('📤 File size: $fileSize bytes');

      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          imagePath,
          filename: imagePath.split('/').last,
        ),
      });

      final response = await _dio.post(
        ApiConstants.uploadEndpoint,
        data: formData,
        options: Options(
          headers: {
            ApiConstants.deviceIdHeader: deviceId,
          },
        ),
        onSendProgress: (sent, total) {
          final progress = (sent / total * 100).toStringAsFixed(1);
          debugPrint('📤 Upload progress: $progress% ($sent/$total)');
        },
        onReceiveProgress: (received, total) {
          if (total != -1) {
            final progress = (received / total * 100).toStringAsFixed(1);
            debugPrint('📥 Receive progress: $progress%');
          }
        },
      );

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response data: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return UploadResponse.fromJson(response.data);
      } else {
        throw Exception('Upload failed with status: ${response.statusCode}');
      }
    } on DioException catch (e) {
      debugPrint('Dio error: ${e.type}');
      debugPrint('Dio message: ${e.message}');
      debugPrint('Dio response: ${e.response?.data}');
      
      if (e.type == DioExceptionType.connectionTimeout) {
        throw Exception('Connection timeout. Please check your network.');
      } else if (e.type == DioExceptionType.sendTimeout) {
        throw Exception('Upload timeout. Please try with a smaller image.');
      } else if (e.type == DioExceptionType.receiveTimeout) {
        throw Exception('Server response timeout. Please try again.');
      } else if (e.type == DioExceptionType.connectionError) {
        throw Exception('Cannot connect to server. Please check if server is running.');
      } else {
        throw Exception(e.message ?? 'Upload failed');
      }
    } catch (e) {
      debugPrint('Upload error: $e');
      rethrow;
    }
  }

  Future<RegenerateResponse> regenerateCartoon(String originalId) async {
    try {
      final deviceId = await _getDeviceId();

      debugPrint('🔄 Regenerating cartoon for originalId: $originalId');

      final response = await _dio.post(
        '${ApiConstants.regenerateEndpoint}/$originalId',
        options: Options(
          headers: {
            ApiConstants.deviceIdHeader: deviceId,
          },
        ),
      );

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response data: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return RegenerateResponse.fromJson(response.data);
      } else {
        throw Exception('Regenerate failed with status: ${response.statusCode}');
      }
    } on DioException catch (e) {
      debugPrint('Regenerate error: ${e.message}');
      throw Exception(e.message ?? 'Regenerate failed');
    } catch (e) {
      debugPrint('Regenerate error: $e');
      rethrow;
    }
  }

  Future<DownloadResponse> downloadCartoon(String cartoonId) async {
    try {
      final deviceId = await _getDeviceId();

      debugPrint('💾 Downloading cartoon with cartoonId: $cartoonId');

      final response = await _dio.post(
        '${ApiConstants.downloadEndpoint}/$cartoonId',
        options: Options(
          headers: {
            ApiConstants.deviceIdHeader: deviceId,
          },
        ),
      );

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response data: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return DownloadResponse.fromJson(response.data);
      } else {
        throw Exception('Download failed with status: ${response.statusCode}');
      }
    } on DioException catch (e) {
      debugPrint('❌ Download error: ${e.message}');
      throw Exception(e.message ?? 'Download failed');
    } catch (e) {
      debugPrint('❌ Download error: $e');
      rethrow;
    }
  }

  Future<OriginalsResponse> getOriginals() async {
    try {
      final deviceId = await _getDeviceId();

      debugPrint('📋 Fetching originals');

      final response = await _dio.get(
        ApiConstants.originalsEndpoint,
        options: Options(
          headers: {
            ApiConstants.deviceIdHeader: deviceId,
          },
        ),
      );

      debugPrint('📥 Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        return OriginalsResponse.fromJson(response.data);
      } else {
        throw Exception('Get originals failed with status: ${response.statusCode}');
      }
    } on DioException catch (e) {
      debugPrint('❌ Get originals error: ${e.message}');
      throw Exception(e.message ?? 'Get originals failed');
    } catch (e) {
      debugPrint('❌ Get originals error: $e');
      rethrow;
    }
  }

  Future<DownloadedFacesResponse> getDownloadedFaces({
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final deviceId = await _getDeviceId();

      debugPrint('📋 Fetching downloaded faces');

      final response = await _dio.get(
        ApiConstants.downloadedFacesEndpoint,
        queryParameters: {
          'page': page,
          'limit': limit,
        },
        options: Options(
          headers: {
            ApiConstants.deviceIdHeader: deviceId,
          },
        ),
      );

      debugPrint('📥 Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        return DownloadedFacesResponse.fromJson(response.data);
      } else {
        throw Exception('Get downloaded faces failed with status: ${response.statusCode}');
      }
    } on DioException catch (e) {
      debugPrint('❌ Get downloaded faces error: ${e.message}');
      throw Exception(e.message ?? 'Get downloaded faces failed');
    } catch (e) {
      debugPrint('❌ Get downloaded faces error: $e');
      rethrow;
    }
  }

  Future<String?> downloadImageToFile(String imageUrl, String savePath) async {
    try {
      debugPrint('⬇️ Downloading image from: $imageUrl');

      final response = await _dio.download(
        imageUrl,
        savePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            final progress = (received / total * 100).toStringAsFixed(1);
            debugPrint('⬇️ Download progress: $progress%');
          }
        },
      );

      if (response.statusCode == 200) {
        debugPrint('✅ Image saved to: $savePath');
        return savePath;
      } else {
        debugPrint('❌ Failed to download image: ${response.statusCode}');
        return null;
      }
    } on DioException catch (e) {
      debugPrint('❌ Download image error: ${e.message}');
      return null;
    } catch (e) {
      debugPrint('❌ Download image error: $e');
      return null;
    }
  }
}
