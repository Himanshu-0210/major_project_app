import 'package:flutter/material.dart'; 
import '../models/classification_model.dart';

class PredictionCard extends StatelessWidget {
  final List<Prediction> predictions;
  const PredictionCard({super.key, required this.predictions});

  @override
  Widget build(BuildContext context) {
    final top = predictions.take(3).toList();
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Top predictions', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            for (var p in top)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: Row(
                  children: [
                    Expanded(child: Text(p.label, style: const TextStyle(fontSize: 16))),
                    Text('${(p.confidence * 100).toStringAsFixed(1)}%'),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}