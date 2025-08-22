import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

// Use ML Kit only on mobile to avoid web issues
// Add to pubspec: google_mlkit_face_detection: ^0.11.0
// (If you can't add now, the code still runs with the fallback.)

class DetectedFaceRect {
  final double left, top, width, height;
  const DetectedFaceRect(this.left, this.top, this.width, this.height);
}

class FaceDetectionService {
  static Future<DetectedFaceRect?> detectFaceRect(Uint8List pngSquare) async {
    if (kIsWeb) {
      // web fallback: return a central box (safe guess), improved by image ratio
      final im = img.decodePng(pngSquare);
      if (im == null) return null;
      final w = im.width.toDouble(), h = im.height.toDouble();
      final boxW = w * 0.45, boxH = h * 0.55;
      print(
          '🌐 Web fallback face detection: ${boxW.toInt()}x${boxH.toInt()} at center');
      return DetectedFaceRect((w - boxW) / 2, (h - boxH) / 2, boxW, boxH);
    }

    try {
      // MOBILE path with ML Kit
      // Import inside function to avoid analyzer errors on web.
      // ignore: always_use_package_imports
      // ignore_for_file: implementation_imports

      // For now, use the fallback since ML Kit isn't added to pubspec yet
      final im = img.decodePng(pngSquare);
      if (im == null) return null;
      final w = im.width.toDouble(), h = im.height.toDouble();
      final boxW = w * 0.45, boxH = h * 0.55;
      print(
          '📱 Mobile fallback face detection: ${boxW.toInt()}x${boxH.toInt()} at center');
      return DetectedFaceRect((w - boxW) / 2, (h - boxH) / 2, boxW, boxH);

      /*
      // TODO: Uncomment when ML Kit is added to pubspec.yaml
      import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart' as ml;

      final im = img.decodePng(pngSquare);
      if (im == null) return null;

      final input = ml.InputImage.fromBytes(
        bytes: Uint8List.fromList(pngSquare),
        inputImageData: ml.InputImageData(
          size: Size(im.width.toDouble(), im.height.toDouble()),
          imageRotation: ml.InputImageRotation.rotation0deg,
          inputImageFormat: ml.InputImageFormatMethods.fromRawValue('RGBA8888')!,
          planeData: [ml.InputImagePlaneMetadata(bytesPerRow: im.width * 4, height: im.height, width: im.width)],
        ),
      );
      final opts = ml.FaceDetectorOptions(
        enableLandmarks: true,
        enableContours: true,
        performanceMode: ml.FaceDetectorMode.accurate,
      );
      final detector = ml.FaceDetector(options: opts);
      final faces = await detector.processImage(input);
      await detector.close();
      if (faces.isEmpty) return null;
      final b = faces.first.boundingBox; // assume one face
      print('🤖 ML Kit face detection: ${b.width.toInt()}x${b.height.toInt()} at (${b.left.toInt()}, ${b.top.toInt()})');
      return DetectedFaceRect(b.left, b.top, b.width, b.height);
      */
    } catch (e) {
      print('⚠️ Face detection error: $e, using fallback');
      // fallback
      final im = img.decodePng(pngSquare);
      if (im == null) return null;
      final w = im.width.toDouble(), h = im.height.toDouble();
      final boxW = w * 0.45, boxH = h * 0.55;
      return DetectedFaceRect((w - boxW) / 2, (h - boxH) / 2, boxW, boxH);
    }
  }
}
