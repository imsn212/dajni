import 'package:flutter/material.dart';
import '../utils/diagnosis_utils.dart';

class SystemSelectorWidget extends StatelessWidget {
  final List<String> systems;
  final Function(String) onSystemSelected;

  const SystemSelectorWidget({
    super.key,
    required this.systems,
    required this.onSystemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: systems.length,
      itemBuilder: (context, index) {
        final system = systems[index];
        final arabicName = DiagnosisUtils.getSystemInArabic(system);
        
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: InkWell(
              onTap: () => onSystemSelected(system),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    begin: Alignment.centerRight,
                    end: Alignment.centerLeft,
                    colors: [
                      _getSystemColor(system).withOpacity(0.1),
                      _getSystemColor(system).withOpacity(0.3),
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _getSystemColor(system).withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _getSystemIcon(system),
                        size: 32,
                        color: _getSystemColor(system),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Text(
                        arabicName,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _getSystemColor(system),
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: _getSystemColor(system).withOpacity(0.7),
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getSystemColor(String system) {
    switch (system) {
      case 'respiratory_nervous':
        return Colors.blue;
      case 'digestive':
        return Colors.green;
      case 'droppings':
        return Colors.brown;
      case 'malnutrition':
        return Colors.orange;
      case 'all_symptoms':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getSystemIcon(String system) {
    switch (system) {
      case 'respiratory_nervous':
        return Icons.air;
      case 'digestive':
        return Icons.restaurant;
      case 'droppings':
        return Icons.water_drop;
      case 'malnutrition':
        return Icons.warning;
      case 'all_symptoms':
        return Icons.list_alt;
      default:
        return Icons.medical_services;
    }
  }
}
