import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../core/models/style_models.dart';

class LocalHairOverlay extends StatelessWidget {
  const LocalHairOverlay({
    super.key,
    required this.userImage,
    this.aiPreviewBytes, // ← new
    this.opacity = 0.85,
  });

  final ImageProvider userImage;
  final Uint8List? aiPreviewBytes;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    if (aiPreviewBytes != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image(
            image: userImage,
            fit: BoxFit.cover,
          ),
          Opacity(
            opacity: opacity,
            child: Image.memory(
              aiPreviewBytes!,
              fit: BoxFit.cover,
            ),
          ),
        ],
      );
    }

    // Fallback: old line overlay (unchanged)
    return CustomPaint(
      painter: HairlinePainter(),
      child: Image(image: userImage, fit: BoxFit.cover),
    );
  }

  static Future<ui.Image> applyStyleOverlay({
    required ui.Image baseImage,
    required FadeStyle fadeStyle,
    required double height, // 0..100
    required double contrast, // 0..100
    required double smoothness, // 0..1
    required bool lineup,
    required bool emphasiseSide,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final size = Size(baseImage.width.toDouble(), baseImage.height.toDouble());

    // Draw the original image first
    canvas.drawImageRect(
      baseImage,
      Rect.fromLTWH(
          0, 0, baseImage.width.toDouble(), baseImage.height.toDouble()),
      Offset.zero & size,
      Paint(),
    );

    // Create hair overlay based on style
    _drawHairOverlay(canvas, size, fadeStyle, height, contrast, smoothness,
        lineup, emphasiseSide);

    final picture = recorder.endRecording();
    return picture.toImage(baseImage.width, baseImage.height);
  }

  static void _drawHairOverlay(
    Canvas canvas,
    Size size,
    FadeStyle fadeStyle,
    double height,
    double contrast,
    double smoothness,
    bool lineup,
    bool emphasiseSide,
  ) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Calculate fade parameters
    final normalizedHeight = height / 100.0; // Convert to 0-1
    final normalizedContrast = contrast / 100.0; // Convert to 0-1
    final fadeTop = size.height * (0.1 + 0.3 * (1.0 - normalizedHeight));
    final fadeBottom = size.height * (0.7 + 0.2 * normalizedHeight);

    switch (fadeStyle) {
      case FadeStyle.low:
        _drawLowFade(canvas, size, paint, fadeTop, fadeBottom,
            normalizedContrast, smoothness, lineup, emphasiseSide);
        break;
      case FadeStyle.mid:
        _drawMidFade(canvas, size, paint, fadeTop, fadeBottom,
            normalizedContrast, smoothness, lineup, emphasiseSide);
        break;
      case FadeStyle.high:
        _drawHighFade(canvas, size, paint, fadeTop, fadeBottom,
            normalizedContrast, smoothness, lineup, emphasiseSide);
        break;
      case FadeStyle.drop:
        _drawDropFade(canvas, size, paint, fadeTop, fadeBottom,
            normalizedContrast, smoothness, lineup, emphasiseSide);
        break;
      case FadeStyle.burst:
        _drawBurstFade(canvas, size, paint, fadeTop, fadeBottom,
            normalizedContrast, smoothness, lineup, emphasiseSide);
        break;
      case FadeStyle.skin:
        _drawSkinFade(canvas, size, paint, fadeTop, fadeBottom,
            normalizedContrast, smoothness, lineup, emphasiseSide);
        break;
      case FadeStyle.taper:
        _drawTaperFade(canvas, size, paint, fadeTop, fadeBottom,
            normalizedContrast, smoothness, lineup, emphasiseSide);
        break;
      case FadeStyle.temple:
        _drawTempleFade(canvas, size, paint, fadeTop, fadeBottom,
            normalizedContrast, smoothness, lineup, emphasiseSide);
        break;
    }
  }

  static void _drawLowFade(
      Canvas canvas,
      Size size,
      Paint paint,
      double fadeTop,
      double fadeBottom,
      double contrast,
      double smoothness,
      bool lineup,
      bool emphasiseSide) {
    final startOpacity = 0.1 + contrast * 0.3;
    final endOpacity = 0.5 + contrast * 0.4;

    paint.shader = ui.Gradient.linear(
      Offset(0, fadeTop),
      Offset(0, fadeBottom),
      [
        Colors.black.withOpacity(startOpacity),
        Colors.black.withOpacity(endOpacity),
      ],
      [0.0, 1.0],
    );

    final path = Path();
    path.moveTo(0, fadeTop);
    path.lineTo(size.width, fadeTop * 1.2);
    path.lineTo(size.width, fadeBottom);
    path.lineTo(0, fadeBottom * 0.9);
    path.close();

    canvas.drawPath(path, paint);
  }

  static void _drawMidFade(
      Canvas canvas,
      Size size,
      Paint paint,
      double fadeTop,
      double fadeBottom,
      double contrast,
      double smoothness,
      bool lineup,
      bool emphasiseSide) {
    final startOpacity = 0.2 + contrast * 0.3;
    final endOpacity = 0.6 + contrast * 0.3;

    paint.shader = ui.Gradient.radial(
      Offset(size.width * 0.5, fadeTop + (fadeBottom - fadeTop) * 0.3),
      size.width * 0.4,
      [
        Colors.black.withOpacity(startOpacity),
        Colors.black.withOpacity(endOpacity),
      ],
      [0.0, 1.0],
    );

    final path = Path();
    path.moveTo(0, fadeTop);
    path.quadraticBezierTo(
        size.width * 0.5, fadeTop * 0.8, size.width, fadeTop);
    path.lineTo(size.width, fadeBottom);
    path.quadraticBezierTo(size.width * 0.5, fadeBottom * 1.1, 0, fadeBottom);
    path.close();

    canvas.drawPath(path, paint);
  }

  static void _drawHighFade(
      Canvas canvas,
      Size size,
      Paint paint,
      double fadeTop,
      double fadeBottom,
      double contrast,
      double smoothness,
      bool lineup,
      bool emphasiseSide) {
    final startOpacity = 0.3 + contrast * 0.4;
    final endOpacity = 0.7 + contrast * 0.3;

    paint.shader = ui.Gradient.linear(
      Offset(0, fadeTop * 0.6),
      Offset(0, fadeBottom * 0.8),
      [
        Colors.black.withOpacity(startOpacity),
        Colors.black.withOpacity(endOpacity),
      ],
      [0.0, 1.0],
    );

    final path = Path();
    path.moveTo(0, fadeTop * 0.6);
    path.lineTo(size.width, fadeTop * 0.7);
    path.lineTo(size.width, fadeBottom * 0.8);
    path.lineTo(0, fadeBottom * 0.7);
    path.close();

    canvas.drawPath(path, paint);
  }

  static void _drawDropFade(
      Canvas canvas,
      Size size,
      Paint paint,
      double fadeTop,
      double fadeBottom,
      double contrast,
      double smoothness,
      bool lineup,
      bool emphasiseSide) {
    final startOpacity = 0.2 + contrast * 0.3;
    final endOpacity = 0.6 + contrast * 0.4;

    paint.shader = ui.Gradient.radial(
      Offset(size.width * 0.2, fadeTop + (fadeBottom - fadeTop) * 0.6),
      size.width * 0.3,
      [
        Colors.black.withOpacity(startOpacity),
        Colors.black.withOpacity(endOpacity),
      ],
      [0.0, 1.0],
    );

    final path = Path();
    path.moveTo(0, fadeTop);
    path.quadraticBezierTo(
        size.width * 0.3, fadeTop * 1.3, size.width * 0.6, fadeTop);
    path.lineTo(size.width * 0.8, fadeBottom);
    path.quadraticBezierTo(size.width * 0.4, fadeBottom * 1.2, 0, fadeBottom);
    path.close();

    canvas.drawPath(path, paint);
  }

  static void _drawBurstFade(
      Canvas canvas,
      Size size,
      Paint paint,
      double fadeTop,
      double fadeBottom,
      double contrast,
      double smoothness,
      bool lineup,
      bool emphasiseSide) {
    final startOpacity = 0.15 + contrast * 0.3;
    final endOpacity = 0.55 + contrast * 0.4;

    final centerX = emphasiseSide ? size.width * 0.7 : size.width * 0.3;
    final centerY = fadeTop + (fadeBottom - fadeTop) * 0.5;

    paint.shader = ui.Gradient.radial(
      Offset(centerX, centerY),
      size.width * 0.25,
      [
        Colors.black.withOpacity(startOpacity),
        Colors.black.withOpacity(endOpacity),
      ],
      [0.0, 1.0],
    );

    final path = Path();
    final radius = size.width * 0.15;
    path.addOval(
        Rect.fromCircle(center: Offset(centerX, centerY), radius: radius));

    canvas.drawPath(path, paint);
  }

  static void _drawSkinFade(
      Canvas canvas,
      Size size,
      Paint paint,
      double fadeTop,
      double fadeBottom,
      double contrast,
      double smoothness,
      bool lineup,
      bool emphasiseSide) {
    final startOpacity = 0.4 + contrast * 0.4;
    final endOpacity = 0.8 + contrast * 0.2;

    paint.shader = ui.Gradient.linear(
      Offset(0, fadeTop * 0.5),
      Offset(0, fadeBottom * 0.7),
      [
        Colors.black.withOpacity(startOpacity),
        Colors.black.withOpacity(endOpacity),
      ],
      [0.0, 1.0],
    );

    final path = Path();
    path.moveTo(0, fadeTop * 0.5);
    path.lineTo(size.width, fadeTop * 0.6);
    path.lineTo(size.width, fadeBottom * 0.7);
    path.lineTo(0, fadeBottom * 0.6);
    path.close();

    canvas.drawPath(path, paint);
  }

  static void _drawTaperFade(
      Canvas canvas,
      Size size,
      Paint paint,
      double fadeTop,
      double fadeBottom,
      double contrast,
      double smoothness,
      bool lineup,
      bool emphasiseSide) {
    final startOpacity = 0.1 + contrast * 0.2;
    final endOpacity = 0.4 + contrast * 0.3;

    paint.shader = ui.Gradient.linear(
      Offset(0, fadeTop),
      Offset(0, fadeBottom * 1.2),
      [
        Colors.black.withOpacity(startOpacity),
        Colors.black.withOpacity(endOpacity),
      ],
      [0.0, 1.0],
    );

    final path = Path();
    path.moveTo(0, fadeTop);
    path.lineTo(size.width, fadeTop * 1.1);
    path.lineTo(size.width, fadeBottom * 1.2);
    path.lineTo(0, fadeBottom * 1.1);
    path.close();

    canvas.drawPath(path, paint);
  }

  static void _drawTempleFade(
      Canvas canvas,
      Size size,
      Paint paint,
      double fadeTop,
      double fadeBottom,
      double contrast,
      double smoothness,
      bool lineup,
      bool emphasiseSide) {
    final startOpacity = 0.2 + contrast * 0.3;
    final endOpacity = 0.5 + contrast * 0.3;

    final templeWidth = size.width * 0.3;
    final templeHeight = (fadeBottom - fadeTop) * 0.6;

    paint.shader = ui.Gradient.radial(
      Offset(templeWidth * 0.5, fadeTop + templeHeight * 0.5),
      templeWidth * 0.4,
      [
        Colors.black.withOpacity(startOpacity),
        Colors.black.withOpacity(endOpacity),
      ],
      [0.0, 1.0],
    );

    final leftPath = Path();
    leftPath.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(0, fadeTop, templeWidth, templeHeight),
      Radius.circular(templeWidth * 0.2),
    ));

    final rightPath = Path();
    rightPath.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(
          size.width - templeWidth, fadeTop, templeWidth, templeHeight),
      Radius.circular(templeWidth * 0.2),
    ));

    canvas.drawPath(leftPath, paint);
    canvas.drawPath(rightPath, paint);
  }
}

class HairlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.3)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    // Draw simple hairline overlay as fallback
    final path = Path();
    path.moveTo(0, size.height * 0.2);
    path.quadraticBezierTo(
        size.width * 0.5, size.height * 0.15, size.width, size.height * 0.2);
    path.lineTo(size.width, size.height * 0.6);
    path.quadraticBezierTo(
        size.width * 0.5, size.height * 0.65, 0, size.height * 0.6);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
