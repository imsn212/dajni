import 'package:flutter/material.dart';

class JobsPage extends StatelessWidget {
  const JobsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('فرص العمل')),
      body: const Center(
        child: Text('هنا ستظهر قائمة الوظائف المتاحة', style: TextStyle(fontSize: 18)),
      ),
    );
  }
}
