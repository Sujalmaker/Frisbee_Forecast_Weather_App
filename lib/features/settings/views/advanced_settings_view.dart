import 'package:flutter/material.dart';

class AdvancedSettingsView extends StatelessWidget {
  const AdvancedSettingsView();

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Scaffold(
      backgroundColor: const Color(0xFF222222),
      body: Padding(
        padding: const EdgeInsetsGeometry.fromLTRB(30,110,30,15),
        child: ListView(
          children: [
            Row(
              children: [
                IconButton(
                  icon: Icon(Icons.chevron_left, color: Colors.white, size: 32),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
                Text(
                  "Advanced",
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight(900),
                    color: Colors.white
                  ),  
                )
              ]
            ),
            Divider(color: Color(0xFFF5AAB1)),

          ]
        )
      )
    );
  }
  
}