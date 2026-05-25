import 'package:flutter/material.dart';

import '../../map/repositories/field_repository.dart';

class LocationPicker extends StatelessWidget {
  final String selectedLocation;
  final ValueChanged<String> onLocationChanged;

  const LocationPicker({
    super.key,
    required this.selectedLocation,
    required this.onLocationChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Pull names straight from the repository, grouped by category
    final publicFields = FieldRepository.locations
        .where((f) => f.category == 'public')
        .map((f) => f.name)
        .toList()
      ..sort();
    final collegeFields = FieldRepository.locations
        .where((f) => f.category == 'college' || f.category == 'university')
        .map((f) => f.name)
        .toList()
      ..sort();

    // Ensure the current value actually exists; fall back to first field
    final allNames = [...publicFields, ...collegeFields];
    final safeValue =
        allNames.contains(selectedLocation) ? selectedLocation : allNames.first;

    return Row(
      children: [
        const Text(
          'Location:',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: DropdownButton<String>(
              value: safeValue,
              isExpanded: true,
              dropdownColor: const Color(0xFF272C34),
              icon: const Icon(Icons.keyboard_arrow_down,
                  color: Colors.white, size: 20),
              underline: const SizedBox(),
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w500),
              onChanged: (String? newValue) {
                if (newValue != null) onLocationChanged(newValue);
              },
              items: [
                _header('Public Parks'),
                ...publicFields.map(_item),
                _header('University & College Grounds'),
                ...collegeFields.map(_item),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Non-selectable section header item
  DropdownMenuItem<String> _header(String label) {
    return DropdownMenuItem<String>(
      enabled: false,
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          color: Colors.white38,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  DropdownMenuItem<String> _item(String name) {
    return DropdownMenuItem<String>(
      value: name,
      child: Text(name, overflow: TextOverflow.ellipsis),
    );
  }
}
