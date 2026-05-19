class PlayingField {
  const PlayingField({
    required this.id,
    required this.name,
    required this.category,
    this.institution,
    required this.lat,
    required this.lng,
    required this.radiusMeters,
    required this.frisbeeScore,
  });

  final String id;
  final String name;
  final String category; // 'public', 'college', 'university'
  final String? institution;
  final double lat;
  final double lng;
  final double radiusMeters;
  final double frisbeeScore;

  String get categoryLabel {
    switch (category) {
      case 'public':
        return 'Public park / open space';
      case 'college':
        return institution != null ? '$institution sports ground' : 'College sports ground';
      case 'university':
        return 'University sports ground';
      default:
        return category;
    }
  }
}

class MapState {
  const MapState({required this.fields, this.selectedFieldId});

  final List<PlayingField> fields;
  final String? selectedFieldId;

  PlayingField? get selectedField =>
      selectedFieldId != null
          ? fields.where((f) => f.id == selectedFieldId).firstOrNull
          : null;
}
