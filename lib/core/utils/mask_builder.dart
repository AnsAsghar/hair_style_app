import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:image/image.dart' as img;
import '../models/style_models.dart';

class MaskBuilder {
  /// Builds a PNG mask where TRANSPARENT = editable area, OPAQUE = preserved area.
  /// This is the correct semantics for OpenAI Image Edits API.
  static Future<Uint8List> buildFadeMask({
    required int width,
    required int height,
    required StyleSettings settings,
  }) async {
    print(
        '🎭 Building fade mask: ${width}x${height} (transparent=edit, opaque=preserve)');
    print(
        '📊 Settings - Height: ${settings.height}%, Smoothness: ${settings.smoothness}');

    final mask = img.Image(width: width, height: height, numChannels: 4);

    // OPAQUE everywhere by default (preserve original)
    img.fill(mask, color: img.ColorRgba8(0, 0, 0, 255));

    // AGGRESSIVE SIDE-FOCUSED FADE: Target sides where actual fades happen
    final fadeTop = (height * 0.05).toInt(); // Start from very top
    final fadeBottom = (height * 0.85).toInt(); // Go down to jawline
    final centerX = width / 2;
    final centerY = height / 2;

    final heightFactor = settings.height / 100.0;
    final contrastPow = 1.0 + (settings.contrast / 100.0) * 2.0;

    print('🎯 AGGRESSIVE SIDE-FOCUSED fade: top=$fadeTop, bottom=$fadeBottom');
    print('✂️ Targeting SIDES and BACK for proper fade editing');

    for (int y = fadeTop; y < fadeBottom; y++) {
      for (int x = 0; x < width; x++) {
        // Protect only the core face area (eyes, nose, mouth)
        final distanceFromCenter = math.sqrt(
            (x - centerX) * (x - centerX) + (y - centerY) * (y - centerY));
        final protectedRadius =
            math.min(width, height) * 0.15; // Protect only central 15%

        if (distanceFromCenter < protectedRadius)
          continue; // Skip core face area

        // Focus on side areas for fade editing
        final horizontalFromCenter = (x - centerX).abs() / (width / 2);
        final verticalPosition = (y - fadeTop) / (fadeBottom - fadeTop);

        // Check if we're in side areas (not center)
        final isLeftSide = x < centerX - width * 0.12;
        final isRightSide = x > centerX + width * 0.12;
        final isBackArea = y > centerY + height * 0.1; // Behind face

        if (isLeftSide || isRightSide || isBackArea) {
          double editStrength = 0.0;

          // Style-specific fade patterns with more aggressive editing
          switch (settings.fadeStyle) {
            case FadeStyle.low:
              // Low fade: edit mainly lower sides (60-100% down)
              if (verticalPosition > 0.4) {
                editStrength = (verticalPosition - 0.4) / 0.6;
              }
              break;
            case FadeStyle.mid:
              // Mid fade: edit middle sections (20-80% down)
              if (verticalPosition > 0.1 && verticalPosition < 0.9) {
                final pos = (verticalPosition - 0.1) / 0.8;
                editStrength = 1.0 - (pos - 0.5).abs() * 1.5; // More aggressive
              }
              break;
            case FadeStyle.high:
              // High fade: edit higher up the sides (5-95% down)
              if (verticalPosition > 0.05) {
                editStrength = 1.0 - ((verticalPosition - 0.05) / 0.95);
              }
              break;
            case FadeStyle.skin:
              // Skin fade: aggressive editing at base
              if (verticalPosition > 0.3) {
                editStrength = math.min(1.0, (verticalPosition - 0.3) / 0.2);
              }
              break;
            case FadeStyle.drop:
              // Drop fade: curved pattern behind ears
              if (isBackArea && verticalPosition > 0.2) {
                editStrength = (verticalPosition - 0.2) / 0.8;
              }
              break;
            case FadeStyle.burst:
              // Burst fade: circular pattern around ears
              if ((isLeftSide || isRightSide) &&
                  verticalPosition > 0.1 &&
                  verticalPosition < 0.9) {
                final earDistance = (verticalPosition - 0.4).abs();
                editStrength = 1.0 - (earDistance / 0.5);
              }
              break;
            case FadeStyle.taper:
              // Taper: subtle editing, mainly at hairline edges
              if (verticalPosition > 0.5) {
                editStrength = (verticalPosition - 0.5) / 0.5 * 0.8;
              }
              break;
            case FadeStyle.temple:
              // Temple fade: focus on temple areas only
              if ((isLeftSide || isRightSide) && verticalPosition < 0.7) {
                editStrength = (0.7 - verticalPosition) / 0.7;
              }
              break;
          }

          // Apply height and side emphasis with more intensity
          editStrength *= heightFactor;
          editStrength *= horizontalFromCenter.clamp(0.0, 1.0);

          // Apply smoothness and contrast
          final feather = settings.smoothness.clamp(0.1, 0.95);
          editStrength = editStrength.clamp(0.0, 1.0);
          editStrength = math.pow(editStrength, contrastPow).toDouble();

          // Convert to alpha (0 = transparent = edit, 255 = opaque = keep)
          // Make editing more aggressive by reducing keep amount
          final keepAmount =
              1.0 - (editStrength * feather * 1.2); // 20% more aggressive
          final alpha = (keepAmount * 255).clamp(0, 255).toInt();
          mask.setPixel(x, y, img.ColorRgba8(0, 0, 0, alpha));
        }
      }
    }

    // Line-up == sharp editable edge at top hairline (alpha 0)
    if (settings.lineup) {
      final luH = 8;
      final top = fadeTop.clamp(0, height - 1);
      for (int y = top; y < math.min(top + luH, height); y++) {
        for (int x = 0; x < width; x++) {
          mask.setPixel(x, y, img.ColorRgba8(0, 0, 0, 0)); // force edit
        }
      }
      print('✂️ Applied lineup effect: sharp editable edge');
    }

    final bytes = Uint8List.fromList(img.encodePng(mask));
    print('✅ Mask (transparent=edit) bytes=${bytes.length}');
    return bytes;
  }

  /// Create a hair mask based on face detection (if available)
  static Future<Uint8List> buildHairRegionMask({
    required int width,
    required int height,
    required StyleSettings settings,
    ui.Rect? faceRect, // Optional face detection bounds
  }) async {
    // If we have face detection, create a more precise mask
    if (faceRect != null) {
      return _buildFaceAwareMask(width, height, settings, faceRect);
    }

    // Otherwise use the standard approach
    return buildFadeMask(width: width, height: height, settings: settings);
  }

  /// Build mask with face detection awareness - SCALP ONLY
  static Future<Uint8List> _buildFaceAwareMask(
    int width,
    int height,
    StyleSettings settings,
    ui.Rect faceRect,
  ) async {
    final mask = img.Image(width: width, height: height, numChannels: 4);

    // Face bounds
    final fx = faceRect.left, fy = faceRect.top;
    final fw = faceRect.width, fh = faceRect.height;

    // FADE-FOCUSED: Target sides and back where actual fades happen
    final fadeTop = (fy - 0.25 * fh).clamp(0.0, height.toDouble()).toInt();
    final fadeBottom = (fy + fh * 0.80)
        .clamp(0.0, height.toDouble())
        .toInt(); // Include sides down to jawline level

    // Wider to include proper side fade areas
    final left = (fx - 0.40 * fw).clamp(0.0, width.toDouble()).toInt();
    final right = (fx + fw + 0.40 * fw).clamp(0.0, width.toDouble()).toInt();

    print(
        '🎯 FADE-FOCUSED mask: fadeTop=$fadeTop, fadeBottom=$fadeBottom, width=${right - left}');
    print('✂️ Targeting SIDES and BACK for proper fade editing');

    img.fill(mask, color: img.ColorRgba8(0, 0, 0, 255)); // KEEP by default

    // Face protection zone
    final faceCenterX = fx + fw / 2;
    final faceCenterY = fy + fh / 2;
    final faceRadius = math.max(fw, fh) / 2.5; // Protect core face area

    final heightFactor = settings.height / 100.0;
    final contrastPow = 1.0 + (settings.contrast / 100.0) * 2.0;

    for (int y = fadeTop; y < fadeBottom; y++) {
      for (int x = left; x < right; x++) {
        // Skip core face area (eyes, nose, mouth)
        final distanceFromFace = math.sqrt(
            (x - faceCenterX) * (x - faceCenterX) +
                (y - faceCenterY) * (y - faceCenterY));
        if (distanceFromFace < faceRadius) continue;

        // Check if we're in the side/back areas where fades should be
        final isLeftSide = x < faceCenterX - fw * 0.15;
        final isRightSide = x > faceCenterX + fw * 0.15;
        final isBackArea = y > faceCenterY; // Behind face center

        if (isLeftSide || isRightSide || isBackArea) {
          // Calculate edit strength based on fade style and position
          final verticalPosition = (y - fadeTop) / (fadeBottom - fadeTop);
          final horizontalFromCenter = (x - faceCenterX).abs() / (fw / 2);

          double editStrength = 0.0;

          switch (settings.fadeStyle) {
            case FadeStyle.low:
              // Low fade: edit mainly lower sides (60-100% down)
              if (verticalPosition > 0.5) {
                editStrength = (verticalPosition - 0.5) / 0.5;
              }
              break;
            case FadeStyle.mid:
              // Mid fade: edit middle sections (30-80% down)
              if (verticalPosition > 0.2 && verticalPosition < 0.9) {
                final pos = (verticalPosition - 0.2) / 0.7;
                editStrength = 1.0 - (pos - 0.5).abs() * 2; // Peak at middle
              }
              break;
            case FadeStyle.high:
              // High fade: edit higher up the sides (10-90% down)
              if (verticalPosition > 0.1) {
                editStrength = 1.0 - ((verticalPosition - 0.1) / 0.9);
              }
              break;
            case FadeStyle.skin:
              // Skin fade: aggressive editing at base
              if (verticalPosition > 0.4) {
                editStrength = math.min(1.0, (verticalPosition - 0.4) / 0.3);
              }
              break;
            case FadeStyle.drop:
              // Drop fade: curved pattern behind ears
              if (isBackArea && verticalPosition > 0.3) {
                final backDistance = (y - faceCenterY) / (fh * 0.6);
                editStrength = backDistance.clamp(0.0, 1.0);
              }
              break;
            case FadeStyle.burst:
              // Burst fade: circular pattern around ears
              if ((isLeftSide || isRightSide) &&
                  verticalPosition > 0.2 &&
                  verticalPosition < 0.8) {
                final earLevel = fy + fh * 0.2; // Approximate ear level
                final earDistance = (y - earLevel).abs();
                editStrength = 1.0 - (earDistance / (fh * 0.3)).clamp(0.0, 1.0);
              }
              break;
            case FadeStyle.taper:
              // Taper: subtle editing, mainly at hairline edges
              if (verticalPosition > 0.6) {
                editStrength =
                    (verticalPosition - 0.6) / 0.4 * 0.7; // More subtle
              }
              break;
            case FadeStyle.temple:
              // Temple fade: focus on temple areas only
              if ((isLeftSide || isRightSide) && verticalPosition < 0.6) {
                final templeLevel = fy - fh * 0.1; // Temple level
                final templeDistance = (y - templeLevel).abs();
                editStrength =
                    1.0 - (templeDistance / (fh * 0.4)).clamp(0.0, 1.0);
              }
              break;
          }

          // Apply height setting and intensity based on distance from face
          editStrength *= heightFactor;
          editStrength *=
              horizontalFromCenter.clamp(0.0, 1.0); // Stronger on far sides

          // Apply contrast and smoothness
          final feather = settings.smoothness.clamp(0.1, 0.95);
          editStrength = editStrength.clamp(0.0, 1.0);
          editStrength = math.pow(editStrength, contrastPow).toDouble();

          // Convert to alpha (0 = transparent = edit, 255 = opaque = keep)
          final keepAmount = 1.0 - (editStrength * feather);
          final alpha = (keepAmount * 255).clamp(0, 255).toInt();
          mask.setPixel(x, y, img.ColorRgba8(0, 0, 0, alpha));
        }
      }
    }

    // Side features for burst/temple/taper (temple circles)
    if (settings.fadeStyle == FadeStyle.burst ||
        settings.fadeStyle == FadeStyle.temple ||
        settings.fadeStyle == FadeStyle.taper) {
      final r = (fw * 0.22).clamp(12.0, width * 0.2).toInt();
      final cy = (fy + 0.12 * fh).toInt();
      final cxl = (fx - 0.12 * fw).toInt();
      final cxr = (fx + fw + 0.12 * fw).toInt();
      void carve(int cx) {
        for (int yy = cy - r; yy <= cy + r; yy++) {
          for (int xx = cx - r; xx <= cx + r; xx++) {
            if (xx < 0 || yy < 0 || xx >= width || yy >= height) continue;
            final dist =
                math.sqrt((xx - cx) * (xx - cx) + (yy - cy) * (yy - cy));
            if (dist <= r) {
              final t = (dist / r).clamp(0.0, 1.0);
              mask.setPixel(xx, yy, img.ColorRgba8(0, 0, 0, (t * 255).toInt()));
            }
          }
        }
      }

      carve(cxl);
      carve(cxr);
      print(
          '🎨 Applied ${settings.fadeStyle.displayName} temple carving - SCALP ONLY');
    }

    return Uint8List.fromList(img.encodePng(mask));
  }
}
