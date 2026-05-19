import 'package:flutter/foundation.dart';

import '../models/map_state.dart';

class MapViewModel extends ChangeNotifier {
  String? _selectedFieldId;
  MapMetric _metric = MapMetric.frisbeeScore;

  void selectField(String? id) {
    _selectedFieldId = id;
    notifyListeners();
  }

  void setMetric(MapMetric metric) {
    _metric = metric;
    notifyListeners();
  }

  MapState get state => MapState(
        fields: _fields,
        selectedFieldId: _selectedFieldId,
        metric: _metric,
      );

  static const _fields = <PlayingField>[
    // ── Public parks & open spaces ──────────────────────────────────────────
    PlayingField(
      id: 'midsummer_common',
      name: 'Midsummer Common',
      category: 'public',
      lat: 52.2107, lng: 0.1241, radiusMeters: 355,
      frisbeeScore: 7.5, precipitationPct: 20, windSpeedMph: 8,
      temperatureC: 14, uvIndex: 3, pollenIndex: 2,
    ),
    PlayingField(
      id: 'jesus_green',
      name: 'Jesus Green',
      category: 'public',
      lat: 52.2142, lng: 0.1229, radiusMeters: 275,
      frisbeeScore: 8.0, precipitationPct: 18, windSpeedMph: 9,
      temperatureC: 14, uvIndex: 3, pollenIndex: 2,
    ),
    PlayingField(
      id: 'parkers_piece',
      name: "Parker's Piece",
      category: 'public',
      lat: 52.2013, lng: 0.1268, radiusMeters: 235,
      frisbeeScore: 7.5, precipitationPct: 22, windSpeedMph: 7,
      temperatureC: 13, uvIndex: 3, pollenIndex: 3,
    ),
    PlayingField(
      id: 'christs_pieces',
      name: "Christ's Pieces",
      category: 'public',
      lat: 52.2049, lng: 0.1250, radiusMeters: 150,
      frisbeeScore: 7.0, precipitationPct: 22, windSpeedMph: 6,
      temperatureC: 13, uvIndex: 3, pollenIndex: 3,
    ),
    PlayingField(
      id: 'coe_fen',
      name: 'Coe Fen',
      category: 'public',
      lat: 52.1968, lng: 0.1150, radiusMeters: 170,
      frisbeeScore: 6.5, precipitationPct: 28, windSpeedMph: 5,
      temperatureC: 13, uvIndex: 2, pollenIndex: 4,
    ),
    PlayingField(
      id: 'sheeps_green',
      name: "Sheep's Green",
      category: 'public',
      lat: 52.1961, lng: 0.1117, radiusMeters: 135,
      frisbeeScore: 6.5, precipitationPct: 28, windSpeedMph: 5,
      temperatureC: 13, uvIndex: 2, pollenIndex: 4,
    ),
    PlayingField(
      id: 'lammas_land',
      name: 'Lammas Land',
      category: 'public',
      lat: 52.1955, lng: 0.1087, radiusMeters: 120,
      frisbeeScore: 6.5, precipitationPct: 30, windSpeedMph: 5,
      temperatureC: 12, uvIndex: 2, pollenIndex: 4,
    ),
    PlayingField(
      id: 'stourbridge_common',
      name: 'Stourbridge Common',
      category: 'public',
      lat: 52.2147, lng: 0.1393, radiusMeters: 405,
      frisbeeScore: 7.5, precipitationPct: 20, windSpeedMph: 10,
      temperatureC: 14, uvIndex: 3, pollenIndex: 2,
    ),
    PlayingField(
      id: 'coldhams_common',
      name: "Coldham's Common",
      category: 'public',
      lat: 52.2077, lng: 0.1454, radiusMeters: 385,
      frisbeeScore: 7.0, precipitationPct: 22, windSpeedMph: 9,
      temperatureC: 14, uvIndex: 3, pollenIndex: 2,
    ),
    PlayingField(
      id: 'cherry_hinton_hall',
      name: 'Cherry Hinton Hall',
      category: 'public',
      lat: 52.1883, lng: 0.1577, radiusMeters: 200,
      frisbeeScore: 7.0, precipitationPct: 24, windSpeedMph: 7,
      temperatureC: 13, uvIndex: 3, pollenIndex: 3,
    ),
    // ── University sports grounds ────────────────────────────────────────────
    PlayingField(
      id: 'fenners',
      name: "Fenner's Cricket Ground",
      category: 'university',
      institution: 'University of Cambridge',
      lat: 52.2037, lng: 0.1323, radiusMeters: 148,
      frisbeeScore: 8.5, precipitationPct: 18, windSpeedMph: 7,
      temperatureC: 14, uvIndex: 3, pollenIndex: 2,
    ),
    PlayingField(
      id: 'univ_sports_centre',
      name: 'University Sports Centre',
      category: 'university',
      institution: 'University of Cambridge',
      lat: 52.2150, lng: 0.0878, radiusMeters: 315,
      frisbeeScore: 8.5, precipitationPct: 16, windSpeedMph: 11,
      temperatureC: 14, uvIndex: 4, pollenIndex: 1,
    ),
    // ── College sports grounds ───────────────────────────────────────────────
    PlayingField(
      id: 'st_johns_fields',
      name: "St John's College Playing Fields",
      category: 'college',
      institution: "St John's College",
      lat: 52.2037, lng: 0.1004, radiusMeters: 192,
      frisbeeScore: 8.0, precipitationPct: 18, windSpeedMph: 8,
      temperatureC: 14, uvIndex: 3, pollenIndex: 2,
    ),
    PlayingField(
      id: 'robinson_sports',
      name: 'Robinson College Sports Ground',
      category: 'college',
      institution: 'Robinson College',
      lat: 52.2003, lng: 0.0989, radiusMeters: 162,
      frisbeeScore: 7.5, precipitationPct: 20, windSpeedMph: 8,
      temperatureC: 13, uvIndex: 3, pollenIndex: 2,
    ),
    PlayingField(
      id: 'kings_sports',
      name: "King's College Sports Ground",
      category: 'college',
      institution: "King's College",
      lat: 52.1988, lng: 0.1041, radiusMeters: 155,
      frisbeeScore: 8.0, precipitationPct: 19, windSpeedMph: 7,
      temperatureC: 14, uvIndex: 3, pollenIndex: 2,
    ),
    PlayingField(
      id: 'clare_sports',
      name: 'Clare College Sports Ground',
      category: 'college',
      institution: 'Clare College',
      lat: 52.1977, lng: 0.1025, radiusMeters: 140,
      frisbeeScore: 7.5, precipitationPct: 20, windSpeedMph: 7,
      temperatureC: 13, uvIndex: 3, pollenIndex: 2,
    ),
    PlayingField(
      id: 'queens_sports',
      name: "Queens' College Sports Ground",
      category: 'college',
      institution: "Queens' College",
      lat: 52.1984, lng: 0.0984, radiusMeters: 150,
      frisbeeScore: 7.5, precipitationPct: 20, windSpeedMph: 8,
      temperatureC: 13, uvIndex: 3, pollenIndex: 2,
    ),
    PlayingField(
      id: 'pembroke_sports',
      name: 'Pembroke College Sports Ground',
      category: 'college',
      institution: 'Pembroke College',
      lat: 52.1981, lng: 0.1060, radiusMeters: 122,
      frisbeeScore: 7.5, precipitationPct: 21, windSpeedMph: 7,
      temperatureC: 13, uvIndex: 3, pollenIndex: 3,
    ),
    PlayingField(
      id: 'newnham_grounds',
      name: 'Newnham College Grounds',
      category: 'college',
      institution: 'Newnham College',
      lat: 52.1987, lng: 0.1077, radiusMeters: 128,
      frisbeeScore: 7.5, precipitationPct: 21, windSpeedMph: 6,
      temperatureC: 13, uvIndex: 3, pollenIndex: 3,
    ),
    PlayingField(
      id: 'downing_sports',
      name: 'Downing College Sports Ground',
      category: 'college',
      institution: 'Downing College',
      lat: 52.1992, lng: 0.1291, radiusMeters: 122,
      frisbeeScore: 8.0, precipitationPct: 19, windSpeedMph: 7,
      temperatureC: 14, uvIndex: 3, pollenIndex: 2,
    ),
    PlayingField(
      id: 'emmanuel_ground',
      name: 'Emmanuel College Ground',
      category: 'college',
      institution: 'Emmanuel College',
      lat: 52.2022, lng: 0.1342, radiusMeters: 130,
      frisbeeScore: 8.0, precipitationPct: 19, windSpeedMph: 7,
      temperatureC: 14, uvIndex: 3, pollenIndex: 2,
    ),
    PlayingField(
      id: 'fitzwilliam_sports',
      name: 'Fitzwilliam College Sports Ground',
      category: 'college',
      institution: 'Fitzwilliam College',
      lat: 52.2073, lng: 0.0975, radiusMeters: 178,
      frisbeeScore: 7.5, precipitationPct: 18, windSpeedMph: 10,
      temperatureC: 14, uvIndex: 3, pollenIndex: 2,
    ),
    PlayingField(
      id: 'churchill_sports',
      name: 'Churchill College Sports Ground',
      category: 'college',
      institution: 'Churchill College',
      lat: 52.2132, lng: 0.0952, radiusMeters: 202,
      frisbeeScore: 8.0, precipitationPct: 17, windSpeedMph: 11,
      temperatureC: 14, uvIndex: 4, pollenIndex: 1,
    ),
    PlayingField(
      id: 'selwyn_sports',
      name: 'Selwyn College Sports Ground',
      category: 'college',
      institution: 'Selwyn College',
      lat: 52.1997, lng: 0.1017, radiusMeters: 110,
      frisbeeScore: 7.5, precipitationPct: 20, windSpeedMph: 7,
      temperatureC: 13, uvIndex: 3, pollenIndex: 2,
    ),
    PlayingField(
      id: 'trinity_sports',
      name: 'Trinity College Sports Ground',
      category: 'college',
      institution: 'Trinity College',
      lat: 52.2155, lng: 0.1048, radiusMeters: 252,
      frisbeeScore: 8.0, precipitationPct: 17, windSpeedMph: 10,
      temperatureC: 14, uvIndex: 4, pollenIndex: 1,
    ),
    PlayingField(
      id: 'jesus_sports',
      name: 'Jesus College Sports Ground',
      category: 'college',
      institution: 'Jesus College',
      lat: 52.2178, lng: 0.1337, radiusMeters: 157,
      frisbeeScore: 8.0, precipitationPct: 18, windSpeedMph: 9,
      temperatureC: 14, uvIndex: 3, pollenIndex: 2,
    ),
    PlayingField(
      id: 'caius_sports',
      name: 'Gonville & Caius Sports Ground',
      category: 'college',
      institution: 'Gonville & Caius College',
      lat: 52.2046, lng: 0.1008, radiusMeters: 148,
      frisbeeScore: 7.5, precipitationPct: 20, windSpeedMph: 8,
      temperatureC: 13, uvIndex: 3, pollenIndex: 2,
    ),
    PlayingField(
      id: 'girton_sports',
      name: 'Girton College Sports Ground',
      category: 'college',
      institution: 'Girton College',
      lat: 52.2315, lng: 0.0919, radiusMeters: 218,
      frisbeeScore: 7.5, precipitationPct: 16, windSpeedMph: 12,
      temperatureC: 13, uvIndex: 3, pollenIndex: 2,
    ),
  ];
}
