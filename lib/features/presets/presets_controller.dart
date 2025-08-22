import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../core/models/preset_models.dart';
import 'presets_repository.dart';

class PresetsController extends StateNotifier<AsyncValue<List<StylePreset>>> {
  PresetsController(this._repository) : super(const AsyncValue.loading()) {
    loadPresets();
  }

  final PresetsRepository _repository;
  PresetFilter _currentFilter = const PresetFilter();

  PresetFilter get currentFilter => _currentFilter;

  Future<void> loadPresets() async {
    state = const AsyncValue.loading();
    try {
      final presets = _repository.getFilteredPresets(_currentFilter);
      state = AsyncValue.data(presets);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> applyFilter(PresetFilter filter) async {
    _currentFilter = filter;
    await loadPresets();
  }

  Future<void> clearFilter() async {
    _currentFilter = const PresetFilter();
    await loadPresets();
  }

  List<StylePreset> getPopularPresets() {
    return _repository.getPopularPresets();
  }

  StylePreset? getPresetById(String id) {
    return _repository.getPresetById(id);
  }
}

final presetsControllerProvider =
    StateNotifierProvider<PresetsController, AsyncValue<List<StylePreset>>>(
        (ref) {
  final repository = ref.watch(presetsRepositoryProvider);
  return PresetsController(repository);
});
