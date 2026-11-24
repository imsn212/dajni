import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../anatomy_diseases_page.dart';
import '../models/body_part_model.dart';

/// شبكة الأجزاء الفرعية التي لا تملك صورة طبيعية.
/// تتيح الوصول إلى أمراض الأعضاء الداخلية مثل الكبد والكلى وعظام الأجنحة.
class SubPartsGridWidget extends StatelessWidget {
  final List<BodyPartModel> subParts;

  const SubPartsGridWidget({super.key, required this.subParts});

  static const List<Color> _colors = [
    Color(0xFF3B82F6),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFF8B5CF6),
    Color(0xFFEF4444),
    Color(0xFF14B8A6),
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.95,
      ),
      itemCount: subParts.length,
      itemBuilder: (context, index) {
        return _SubPartCard(
          subPart: subParts[index],
          color: _colors[index % _colors.length],
        );
      },
    );
  }
}

class _SubPartCard extends StatelessWidget {
  final BodyPartModel subPart;
  final Color color;

  const _SubPartCard({required this.subPart, required this.color});

  IconData _iconFor(String id) {
    if (id.contains('bone') || id.contains('vertebrae')) {
      return LucideIcons.bone;
    }
    if (id.contains('muscle')) {
      return LucideIcons.dumbbell;
    }
    if (id.contains('feather')) {
      return LucideIcons.feather;
    }
    if (id.contains('joint') ||
        id.contains('tendon') ||
        id.contains('ligament')) {
      return LucideIcons.link;
    }
    return LucideIcons.heartPulse;
  }

  @override
  Widget build(BuildContext context) {
    final diseaseCount = subPart.diseases.length;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AnatomyDiseasesPage(organPart: subPart),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color.withOpacity(0.22)),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(_iconFor(subPart.id), color: color, size: 24),
              ),
              const SizedBox(height: 10),
              Text(
                subPart.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'عدد الأمراض: $diseaseCount',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
