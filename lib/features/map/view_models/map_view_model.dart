import 'package:flutter/foundation.dart';

import '../../../core/models/weather_data.dart';
import '../../../core/services/weather_service.dart';
import '../../../features/settings/services/settings_service.dart';
import '../models/map_state.dart';
import '../repositories/field_repository.dart';

class MapViewModel extends ChangeNotifier {
  MapViewModel({
    required WeatherService weatherService,
    required SettingsService settingsService,
  }) : _weatherService = weatherService,
       _settingsService = settingsService {
    // Recompute frisbee scores whenever the user changes score weights.
    _settingsService.addListener(_onSettingsChanged);
  }

  final WeatherService _weatherService;
  final SettingsService _settingsService;

  String? _selectedFieldId;
  MapMetric _metric = MapMetric.frisbeeScore;
  bool _isLoading = false;

  // Location-only fields — weather fields are null until [loadWeather] runs.
  List<PlayingField> _fields = FieldRepository.locations;

  // Raw weather kept so scores can be recomputed when settings change.
  Map<String, WeatherData> _cachedWeather = {};

  // ── Public API ─────────────────────────────────────────────────────────────

  MapState get state => MapState(
    fields: _fields,
    selectedFieldId: _selectedFieldId,
    metric: _metric,
    isLoading: _isLoading,
  );

  void selectField(String? id) {
    _selectedFieldId = id;
    notifyListeners();
  }

  void setMetric(MapMetric metric) {
    _metric = metric;
    notifyListeners();
  }

  /// Fetches live weather for every field. Safe to call multiple times —
  /// [WeatherService] caches results for 30 minutes.
  Future<void> loadWeather() async {
    _isLoading = true;
    notifyListeners();

    try {
      final locations = {
        for (final f in FieldRepository.locations)
          f.id: (lat: f.lat, lng: f.lng),
      };
      _cachedWeather = await _weatherService.fetchMany(locations);
      _applyWeather();
    } catch (_) {
      // Network failure: keep location-only fields visible, no crash.
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _settingsService.removeListener(_onSettingsChanged);
    super.dispose();
  }

  // ── Private ────────────────────────────────────────────────────────────────

  void _onSettingsChanged() {
    // Score weights changed — recompute without a new network call.
    if (_cachedWeather.isNotEmpty) _applyWeather();
    notifyListeners();
  }

  void _applyWeather() {
    _fields = FieldRepository.addLiveData(
      FieldRepository.locations,
      _cachedWeather,
      _settingsService.state,
    );
  }
}
