import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/classification_model.dart';
import '../widgets/prediction_card.dart';
import '../widgets/tips_section.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ClassificationModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Waste Classifier'),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey.shade100,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: model.imageFile == null
                        ? const Center(child: Text('Pick an image'))
                        : Image.file(model.imageFile!, fit: BoxFit.contain),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (model.busy) const CircularProgressIndicator(),
              if (model.predictions.isNotEmpty)
                PredictionCard(predictions: model.predictions),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Gallery'),
                    onPressed: () async {
                      final XFile? picked = await _picker.pickImage(
                        source: ImageSource.gallery,
                        imageQuality: 85,
                      );
                      if (picked != null) {
                        await model.setImage(File(picked.path));
                      }
                    },
                  ),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Camera'),
                    onPressed: () async {
                      final XFile? picked = await _picker.pickImage(
                        source: ImageSource.camera,
                        imageQuality: 85,
                      );
                      if (picked != null) {
                        await model.setImage(File(picked.path));
                      }
                    },
                  ),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.analytics),
                    label: const Text('Classify'),
                    onPressed: (model.imageFile != null && !model.busy)
                        ? () => model.classify()
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Divider(),
              TipsSection(
                predictions: model.predictions,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
