import '../models/map_state.dart';

class MapViewModel {
  const MapViewModel();

  MapState get state => const MapState(
    description: 'Radar and venue conditions will live here.',
  );
}
