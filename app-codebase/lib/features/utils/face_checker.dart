import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FaceChecker {
  static Future<bool> isFaceAvailable(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);

    final options = FaceDetectorOptions(
      performanceMode: FaceDetectorMode.fast,
      enableContours: false,
      enableLandmarks: false,
      enableClassification: false,
    );
    final faceDetector = FaceDetector(options: options);
    final faces = await faceDetector.processImage(inputImage);
    await faceDetector.close();
    return faces.isNotEmpty;
  }
}
