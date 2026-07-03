import 'package:flutter/material.dart';

class LocationSelectionPage extends StatelessWidget {
  const LocationSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تحديد الموقع')),
      body: const Center(
        child: Text(
          'اختر موقع المزرعة أو فعّل الـ GPS',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
