import 'dart:async';
import 'dart:developer' as dev;
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/analytics/analytics_service.dart';
import '../../core/models/style_models.dart';

class PreviewController extends StateNotifier<PreviewState> {
  PreviewController(this._analyticsController) : super(const PreviewState());

  final AnalyticsController _analyticsController;

  Timer? _updateTimer;
  static const _updateThrottleMs = 16; // 60fps budget

  // Performance tracking for acceptance criteria (≤300ms p95)
  final List<Duration> _updateTimes = [];

  Future<void> importFromCamera() async {
    state = state.copyWith(isProcessing: true, error: null);

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw Exception('No camera available');
      }

      // TODO: Implement camera preview screen
      // For now, simulate with image picker camera
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.camera);

      if (image != null) {
        await _processImage(image.path, image.readAsBytes());
      }
    } catch (e) {
      state = state.copyWith(isProcessing: false, error: e.toString());
    }
  }

  Future<void> importFromGallery() async {
    state = state.copyWith(isProcessing: true, error: null);

    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.gallery);

      if (image != null) {
        await _processImage(image.path, image.readAsBytes());
      }
    } catch (e) {
      state = state.copyWith(isProcessing: false, error: e.toString());
    }
  }

  Future<void> _processImage(
      String imagePath, Future<Uint8List> imageBytesFuture) async {
    final startTime = DateTime.now();

    try {
      // Get the actual image bytes
      final imageBytes = await imageBytesFuture;

      // TODO: Implement hair segmentation and mask generation
      // For now, simulate processing
      await Future.delayed(const Duration(milliseconds: 500));

      state = state.copyWith(
        imagePath: imagePath,
        maskPath: imagePath, // Placeholder - should be mask path
        imageBytes: imageBytes,
        isProcessing: false,
        lastUpdateTime: DateTime.now(),
      );

      final processTime = DateTime.now().difference(startTime);
      dev.log('Image processed in ${processTime.inMilliseconds}ms');

      // Track preview initialization
      _analyticsController.trackPreviewInit(imagePath);

      // Check acceptance criteria: first preview ≤ 2s
      if (processTime.inSeconds > 2) {
        dev.log(
            'WARNING: First preview took ${processTime.inSeconds}s (target: ≤2s)');
      }
    } catch (e) {
      state = state.copyWith(isProcessing: false, error: e.toString());
    }
  }

  void updateFadeStyle(FadeStyle style) {
    _throttledUpdate(() {
      state = state.copyWith(
        styleSettings: state.styleSettings.copyWith(fadeStyle: style),
        lastUpdateTime: DateTime.now(),
      );
    });
    _analyticsController.trackStyleSelect(style);
  }

  void updateHeight(double height) {
    _throttledUpdate(() {
      state = state.copyWith(
        styleSettings: state.styleSettings.copyWith(height: height),
        lastUpdateTime: DateTime.now(),
      );
    });
    _analyticsController.trackSliderChange('height', height);
  }

  void updateContrast(double contrast) {
    _throttledUpdate(() {
      state = state.copyWith(
        styleSettings: state.styleSettings.copyWith(contrast: contrast),
        lastUpdateTime: DateTime.now(),
      );
    });
  }

  void updateSmoothness(double smoothness) {
    _throttledUpdate(() {
      state = state.copyWith(
        styleSettings: state.styleSettings.copyWith(smoothness: smoothness),
        lastUpdateTime: DateTime.now(),
      );
    });
  }

  void updateLineup(bool lineup) {
    _throttledUpdate(() {
      state = state.copyWith(
        styleSettings: state.styleSettings.copyWith(lineup: lineup),
        lastUpdateTime: DateTime.now(),
      );
    });
  }

  void updateEmphasiseSide(bool emphasise) {
    _throttledUpdate(() {
      state = state.copyWith(
        styleSettings: state.styleSettings.copyWith(emphasiseSide: emphasise),
        lastUpdateTime: DateTime.now(),
      );
    });
  }

  void resetSettings() {
    state = state.copyWith(
      styleSettings: const StyleSettings(),
      lastUpdateTime: DateTime.now(),
    );
  }

  void _throttledUpdate(VoidCallback update) {
    final startTime = DateTime.now();

    _updateTimer?.cancel();
    _updateTimer = Timer(const Duration(milliseconds: _updateThrottleMs), () {
      update();

      final updateTime = DateTime.now().difference(startTime);
      _updateTimes.add(updateTime);

      // Keep only recent measurements for p95 calculation
      if (_updateTimes.length > 100) {
        _updateTimes.removeAt(0);
      }

      // Check p95 latency target (≤300ms)
      if (_updateTimes.length >= 20) {
        final sorted = List<Duration>.from(_updateTimes)..sort();
        final p95Index = (sorted.length * 0.95).floor();
        final p95Time = sorted[p95Index];

        if (p95Time.inMilliseconds > 300) {
          dev.log(
              'WARNING: p95 update time ${p95Time.inMilliseconds}ms (target: ≤300ms)');
        }
      }
    });
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }
}

final previewControllerProvider =
    StateNotifierProvider<PreviewController, PreviewState>((ref) {
  final analyticsController = ref.read(analyticsControllerProvider.notifier);
  return PreviewController(analyticsController);
});

typedef VoidCallback = void Function();
