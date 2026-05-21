import 'package:flutter/material.dart';

class LocationPicker extends StatelessWidget {
  // --- ADDED THESE VARIABLES ---
  final String selectedLocation;
  final ValueChanged<String> onLocationChanged;

  const LocationPicker({
    super.key, 
    required this.selectedLocation, 
    required this.onLocationChanged,
  });

  @override
  Widget build(BuildContext context) {
    final List<String> locations = ['Jesus Green', 'Trinity Field'];

    return Row(
      children: [
        const Text(
          'Location:',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButton<String>(
            value: selectedLocation, 
            dropdownColor: const Color(0xFF272C34), 
            icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 20),
            underline: const SizedBox(), 
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
            onChanged: (String? newValue) {
              if (newValue != null) {
                onLocationChanged(newValue); 
              }
            },
            items: locations.map<DropdownMenuItem<String>>((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}