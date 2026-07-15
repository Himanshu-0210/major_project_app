import 'package:flutter/material.dart';
import '../models/classification_model.dart';

const Map<String, List<String>> _recyclingTipsByLabel = {
  'paper': [
    'Keep paper clean and dry before recycling.',
    'Remove tape, plastic covers, and heavy glue.',
  ],
  'cardboard': [
    'Flatten boxes to save bin space.',
    'Keep greasy food packaging out of dry recycling.',
  ],
  'plastic': [
    'Rinse bottles and containers before recycling.',
    'Check the plastic code used by your local recycler.',
  ],
  'metal': [
    'Rinse cans to remove food residue.',
    'Recycle only empty spray cans.',
  ],
  'glass': [
    'Rinse glass containers before sorting.',
    'Separate by color if your recycler asks for it.',
  ],
  'trash': [
    'Bag non-recyclable waste securely.',
    'Keep batteries, e-waste, and chemicals out of trash bins.',
  ],
};

class TipsSection extends StatelessWidget {
  final List<Prediction> predictions;

  const TipsSection({
    super.key,
    required this.predictions,
  });

  List<String> _generateTips() {
    if (predictions.isEmpty) return [];

    const maxLabelsToUse = 2;
    final tips = <String>{};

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
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.tips_and_updates_rounded, color: scheme.secondary),
            const SizedBox(width: 8),
            const Text(
              'Sorting Tips',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (tips.isEmpty)
          Text(
            'Classify an item to see material-specific recycling guidance.',
            style: TextStyle(color: Colors.grey[700]),
          )
        else
          Column(
            children: tips
                .map(
                  (tip) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 24,
                          width: 24,
                          decoration: BoxDecoration(
                            color: scheme.secondary.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: scheme.secondary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            tip,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }
}
