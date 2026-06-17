import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FaceCropper {
  static Future<Uint8List?> cropFaceFromImage(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);

    final options = FaceDetectorOptions(
      performanceMode: FaceDetectorMode.fast,
      enableContours: false,
      enableLandmarks: false,
      enableClassification: false,
    );

    final faceDetector = FaceDetector(options: options);
    final faces = await faceDetector.processImage(inputImage);

    if (faces.isEmpty){
      return null;
    } 

    final face = faces.first;
    final boundingBox = face.boundingBox;

    final bytes = await File(imagePath).readAsBytes();
    final originalImage = img.decodeImage(bytes);
    if (originalImage == null) return null;

    // // Clamp values to avoid errors
    // final x = boundingBox.left.toInt().clamp(0, originalImage.width);
    // final y = boundingBox.top.toInt().clamp(0, originalImage.height);
    // final w = boundingBox.width.toInt().clamp(1, originalImage.width - x);
    // final h = boundingBox.height.toInt().clamp(1, originalImage.height - y);
    
    final padding = 150; // pixels
    final x = (boundingBox.left - padding).toInt().clamp(0, originalImage.width);
    final y = (boundingBox.top - padding).toInt().clamp(0, originalImage.height);
    final w = (boundingBox.width + 2 * padding).toInt().clamp(1, originalImage.width - x);
    final h = (boundingBox.height + 2 * padding).toInt().clamp(1, originalImage.height - y);

    final cropped = img.copyCrop(originalImage, x: x, y: y, width: w, height: h);
    Uint8List faceBytes = Uint8List.fromList(img.encodeJpg(cropped, quality: 100));
    return faceBytes;
  }
}

