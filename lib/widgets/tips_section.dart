// import 'package:flutter/material.dart'; 

// class TipsSection extends StatelessWidget {
//   const TipsSection({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return const Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text('Recycling Tips', style: TextStyle(fontWeight: FontWeight.bold)),
//         SizedBox(height: 8),
//         Wrap(
//           spacing: 8,
//           runSpacing: 6,
//           children: [
//             TipChip(label: 'Plastic: Rinse & flatten bottles'),
//             TipChip(label: 'Glass: Rinse & separate by color'),
//             TipChip(label: 'Paper: Keep dry; remove staples'),
//             TipChip(label: 'Metal: Rinse & crush cans'),
//             TipChip(label: 'Organic: Compost if possible'),
//           ],
//         ),
//       ],
//     );
//   }
// }

// class TipChip extends StatelessWidget {
//   final String label;
//   const TipChip({super.key, required this.label});

//   @override
//   Widget build(BuildContext context) {
//     return Chip(
//       label: Text(label),
//       backgroundColor: Colors.green.shade50,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//     );
//   }
// }








import 'package:flutter/material.dart';
import '../models/classification_model.dart';  // for Prediction

// Map from label -> recycling tips
const Map<String, List<String>> _recyclingTipsByLabel = {
  'paper': [
    'Keep paper clean and dry before recycling.',
    'Remove staples, tape, and plastic covers.',
  ],
  'cardboard': [
    'Flatten boxes to save bin space.',
    'Remove plastic tape and labels if possible.',
  ],
  'plastic': [
    'Rinse bottles and containers before recycling.',
    'Check the plastic code to see if it’s recyclable in your area.',
  ],
  'metal': [
    'Rinse cans to remove food residue.',
    'Recycle only empty spray cans.',
  ],
  'glass': [
    'Rinse glass containers.',
    'Separate by color if required by your recycler.',
  ],
  // add more labels matching your model classes if needed
};

class TipsSection extends StatelessWidget {
  final List<Prediction> predictions;

  const TipsSection({
    super.key,
    required this.predictions,
  });

  List<String> _generateTips() {
    if (predictions.isEmpty) return [];

    const int maxLabelsToUse = 2; // use top 3 predictions
    final Set<String> tips = {};

    for (final prediction in predictions.take(maxLabelsToUse)) {
      final labelKey = prediction.label.toLowerCase().trim();
      final materialTips = _recyclingTipsByLabel[labelKey];

      if (materialTips != null) {
        tips.addAll(materialTips);
      }
    }

    return tips.toList();
  }

  @override
  Widget build(BuildContext context) {
    final tips = _generateTips();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recycling Tips',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        if (tips.isEmpty)
          Text(
            'Classify an item to see material-specific recycling tips.',
            style: TextStyle(color: Colors.grey[700]),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: tips
                .map(
                  (tip) => Chip(
                    label: Text(
                      tip,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }
}
