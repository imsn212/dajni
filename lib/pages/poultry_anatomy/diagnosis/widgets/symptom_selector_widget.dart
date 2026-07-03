import 'package:flutter/material.dart';
import '../models/symptom_model.dart';

class SymptomSelectorWidget extends StatelessWidget {
  final List<SymptomModel> symptoms;
  final Function(String) onSymptomToggled;

  const SymptomSelectorWidget({
    super.key,
    required this.symptoms,
    required this.onSymptomToggled,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: symptoms.length,
      itemBuilder: (context, index) {
        final symptom = symptoms[index];
        
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: CheckboxListTile(
            title: Text(
              symptom.name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            value: symptom.isSelected,
            onChanged: (bool? value) {
              onSymptomToggled(symptom.name);
            },
            activeColor: Colors.blue.shade600,
            checkColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
          ),
        );
      },
    );
  }
}
