import '../../../core/models/weather_data.dart';
import '../../../core/services/weather_service.dart';
import '../../../features/settings/models/settings_state.dart';
import '../models/map_state.dart';

/// Contains the full list of Cambridge playing field locations and functions to obtain live data
class FieldRepository {
  FieldRepository._();

  static const locations = <PlayingField>[
    // Public parks & open spaces
    PlayingField(
      id: 'midsummer_common',
      name: 'Midsummer Common',
      category: 'public',
      lat: 52.2102,
      lng: 0.1294,
      radiusMeters: 170,
    ),
    PlayingField(
      id: 'jesus_green',
      name: 'Jesus Green',
      category: 'public',
      lat: 52.2120,
      lng: 0.1228,
      radiusMeters: 140,
    ),
    PlayingField(
      id: 'parkers_piece',
      name: "Parker's Piece",
      category: 'public',
      lat: 52.2020,
      lng: 0.1281,
      radiusMeters: 155,
    ),
    PlayingField(
      id: 'christs_pieces',
      name: "Christ's Pieces",
      category: 'public',
      lat: 52.2061,
      lng: 0.1251,
      radiusMeters: 95,
    ),
    PlayingField(
      id: 'lammas_land',
      name: 'Lammas Land',
      category: 'public',
      lat: 52.1970,
      lng: 0.1132,
      radiusMeters: 120,
    ),
    PlayingField(
      id: 'stourbridge_common',
      name: 'Stourbridge Common',
      category: 'public',
      lat: 52.2170,
      lng: 0.1504,
      radiusMeters: 195,
    ),
    PlayingField(
      id: 'coldhams_common',
      name: "Coldham's Common",
      category: 'public',
      lat: 52.2062,
      lng: 0.1548,
      radiusMeters: 275,
    ),
    PlayingField(
      id: 'coleridge_rec',
      name: 'Coleridge Recreation Ground',
      category: 'public',
      lat: 52.1925,
      lng: 0.1441,
      radiusMeters: 105,
    ),
    PlayingField(
      id: 'chesterton_rec',
      name: 'Chesterton Recreation Ground',
      category: 'public',
      lat: 52.2217,
      lng: 0.1388,
      radiusMeters: 180,
    ),
    PlayingField(
      id: 'nightingale_rec',
      name: 'Nightingale Recreation Ground',
      category: 'public',
      lat: 52.1772,
      lng: 0.1493,
      radiusMeters: 115,
    ),
    // ── University sports grounds
    PlayingField(
      id: 'fenners',
      name: "Fenner's Cricket Ground",
      category: 'university',
      institution: 'University of Cambridge',
      lat: 52.1999,
      lng: 0.1320,
      radiusMeters: 100,
    ),
    // ── College sports grounds
    PlayingField(
      id: 'girton_sports',
      name: 'Girton College Sports Ground',
      category: 'college',
      institution: 'Girton College',
      lat: 52.2308,
      lng: 0.0839,
      radiusMeters: 120,
    ),
    PlayingField(
      id: 'st_johns_fields',
      name: "St John's College Playing Fields",
      category: 'college',
      institution: "St John's College",
      lat: 52.2088,
      lng: 0.1088,
      radiusMeters: 175,
    ),
    PlayingField(
      id: 'kings_sports',
      name: "King's & Selwyn College Sports Ground",
      category: 'college',
      institution: "King's & Selwyn College",
      lat: 52.1973,
      lng: 0.0943,
      radiusMeters: 135,
    ),
    PlayingField(
      id: 'clare_sports',
      name: 'Clare College Sports Ground',
      category: 'college',
      institution: 'Clare College',
      lat: 52.1844,
      lng: 0.1288,
      radiusMeters: 140,
    ),
    PlayingField(
      id: 'queens_sports',
      name: "Queens' & Robinson College Sports Ground",
      category: 'college',
      institution: "Queens' & Robinson College",
      lat: 52.1966,
      lng: 0.0903,
      radiusMeters: 130,
    ),
    PlayingField(
      id: 'pembroke_sports',
      name: 'Pembroke College Sports Ground',
      category: 'college',
      institution: 'Pembroke College',
      lat: 52.1922,
      lng: 0.1021,
      radiusMeters: 122,
    ),
    PlayingField(
      id: 'newnham_grounds',
      name: 'Newnham College Grounds',
      category: 'college',
      institution: 'Newnham College',
      lat: 52.1983,
      lng: 0.1077,
      radiusMeters: 70,
    ),
    PlayingField(
      id: 'downing_sports',
      name: 'Downing College Sports Ground',
      category: 'college',
      institution: 'Downing College',
      lat: 52.1944,
      lng: 0.1022,
      radiusMeters: 122,
    ),
    PlayingField(
      id: 'emmanuel_ground',
      name: 'Emmanuel College Ground',
      category: 'college',
      institution: 'Emmanuel College',
      lat: 52.2088,
      lng: 0.0976,
      radiusMeters: 130,
    ),
    PlayingField(
      id: 'fitzwilliam_sports',
      name: 'Fitzwilliam College Sports Ground',
      category: 'college',
      institution: 'Fitzwilliam College',
      lat: 52.2204,
      lng: 0.1057,
      radiusMeters: 115,
    ),
    PlayingField(
      id: 'churchill_sports',
      name: 'Churchill College Sports Ground',
      category: 'college',
      institution: 'Churchill College',
      lat: 52.2131,
      lng: 0.0995,
      radiusMeters: 165,
    ),
    PlayingField(
      id: 'trinity_sports',
      name: 'Trinity College Sports Ground',
      category: 'college',
      institution: 'Trinity College',
      lat: 52.2069,
      lng: 0.1043,
      radiusMeters: 95,
    ),
    PlayingField(
      id: 'jesus_sports',
      name: 'Jesus College Sports Ground',
      category: 'college',
      institution: 'Jesus College',
      lat: 52.2101,
      lng: 0.1253,
      radiusMeters: 85,
    ),
    PlayingField(
      id: 'caius_sports',
      name: 'Gonville & Caius Sports Ground',
      category: 'college',
      institution: 'Gonville & Caius College',
      lat: 52.1975,
      lng: 0.1101,
      radiusMeters: 95,
    ),
    PlayingField(
      id: 'corpus_sports',
      name: 'Corpus Christi Sports Ground',
      category: 'college',
      institution: 'Corpus Christi College',
      lat: 52.2011,
      lng: 0.0985,
      radiusMeters: 110,
    ),
    PlayingField(
      id: 'homerton_sports',
      name: 'Homerton College Sports Ground',
      category: 'college',
      institution: 'Homerton College',
      lat: 52.1852,
      lng: 0.1355,
      radiusMeters: 75,
    ),
    PlayingField(
      id: 'trinity_hall_sports',
      name: 'Trinity Hall Sports Ground',
      category: 'college',
      institution: 'Trinity Hall',
      lat: 52.2161,
      lng: 0.1031,
      radiusMeters: 140,
    ),
    PlayingField(
      id: 'st_catharines_sports',
      name: "St Catharine's College Sports Ground",
      category: 'college',
      institution: "St Catharine's College",
      lat: 52.1933,
      lng: 0.1048,
      radiusMeters: 90,
    ),
  ];

  /// Returns with live weather data applied.
  static List<PlayingField> addLiveData(
    List<PlayingField> fields,
    Map<String, WeatherData> weatherMap,
    SettingsState settings,
  ) {
    return fields.map((field) {
      final weather = weatherMap[field.id];
      if (weather == null) return field;
      return field.copyWithWeather(
        frisbeeScore: WeatherService.computeFrisbeeScore(weather, settings),
        precipitationPct: weather.precipitationProbabilityPct,
        windSpeedMph: weather.windSpeedMph,
        temperatureC: weather.temperatureC,
        uvIndex: weather.uvIndex,
      );
    }).toList();
  }

  // Function to get the latitude and longtitude given a field name used for updating weather forecasts in added events.
  static PlayingField? findByName(String name) {
    return locations.firstWhere(
      (field) => field.name.toLowerCase() == name.toLowerCase(),
      orElse: () => locations.first, // Fallback to first location if not found
    );
  }

}
