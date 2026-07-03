import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/body_part_model.dart';
import 'widgets/normal_images_grid_widget.dart';
import 'controllers/poultry_anatomy_controller.dart';

class BodyPartDetailsPage extends StatelessWidget {
  final BodyPartModel bodyPart;
  const BodyPartDetailsPage({super.key, required this.bodyPart});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(bodyPart.label),
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          if (bodyPart.description != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                bodyPart.description!,
                style: const TextStyle(fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ),
          
          // عرض الصور الطبيعية
          if (bodyPart.normalImages.isNotEmpty)
            Expanded(
              child: NormalImagesGridWidget(
                bodyPart: bodyPart,
              ),
            ),
        ],
      ),
    );
  }

}
