import 'package:flutter/material.dart';
import '../models/classification_model.dart';

class PredictionCard extends StatelessWidget {
  final List<Prediction> predictions;
  const PredictionCard({super.key, required this.predictions});

  @override
  Widget build(BuildContext context) {
    final top = predictions.take(3).toList();
    final best = top.isEmpty ? null : top.first;
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: 42,
                  width: 42,
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.auto_graph_rounded, color: scheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'AI Result',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        best == null
                            ? 'No predictions yet'
                            : 'Best match: ${best.label.toUpperCase()}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            for (final prediction in top)
              _PredictionRow(prediction: prediction),
          ],
        ),
      ),
    );
  }
}

class _PredictionRow extends StatelessWidget {
  final Prediction prediction;

  const _PredictionRow({required this.prediction});

  @override
  Widget build(BuildContext context) {
    final color = _labelColor(prediction.label);
    final percent = (prediction.confidence * 100).clamp(0.0, 100.0).toDouble();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_labelIcon(prediction.label), size: 18, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  prediction.label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                '${percent.toStringAsFixed(1)}%',
                style: TextStyle(fontWeight: FontWeight.w800, color: color),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              minHeight: 8,
              value: prediction.confidence.clamp(0.0, 1.0).toDouble(),
              color: color,
              backgroundColor: color.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }

  Color _labelColor(String label) {
    final colors = {
      'paper': const Color(0xFF2563EB),
      'cardboard': const Color(0xFFB7791F),
      'plastic': const Color(0xFFF59E0B),
      'metal': const Color(0xFF64748B),
      'glass': const Color(0xFF0F766E),
      'trash': const Color(0xFFDC2626),
    };
    return colors[label.toLowerCase()] ?? const Color(0xFF0E9F6E);
  }

  IconData _labelIcon(String label) {
    final icons = {
      'paper': Icons.description_rounded,
      'cardboard': Icons.inventory_2_rounded,
      'plastic': Icons.local_drink_rounded,
      'metal': Icons.settings_rounded,
      'glass': Icons.wine_bar_rounded,
      'trash': Icons.delete_rounded,
    };
    return icons[label.toLowerCase()] ?? Icons.recycling_rounded;
  }
}
