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
    final scheme = Theme.of(context).colorScheme;
    final topPrediction =
        model.predictions.isEmpty ? null : model.predictions.first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('EcoScan AI'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: _StatusPill(
              loaded: model.modelLoaded,
              busy: model.busy,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _HeroPanel(
              imageFile: model.imageFile,
              busy: model.busy,
              topPrediction: topPrediction,
            ),
            const SizedBox(height: 16),
            if (model.errorMessage != null) ...[
              _MessageBanner(message: model.errorMessage!),
              const SizedBox(height: 16),
            ],
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                _PickButton(
                  icon: Icons.photo_library_rounded,
                  label: 'Gallery',
                  onPressed: () => _pickImage(ImageSource.gallery, model),
                ),
                _PickButton(
                  icon: Icons.photo_camera_rounded,
                  label: 'Camera',
                  onPressed: () => _pickImage(ImageSource.camera, model),
                ),
                FilledButton.icon(
                  icon: model.busy
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.auto_awesome_rounded),
                  label: Text(model.busy ? 'Scanning' : 'Classify'),
                  onPressed: (model.imageFile != null && !model.busy)
                      ? () => model.classify()
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (model.predictions.isNotEmpty) ...[
              PredictionCard(predictions: model.predictions),
              const SizedBox(height: 16),
            ],
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE3E8DF)),
              ),
              child: TipsSection(predictions: model.predictions),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    icon: Icons.center_focus_strong_rounded,
                    value: model.imageFile == null ? 'Ready' : 'Image set',
                    label: 'Scanner',
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricTile(
                    icon: Icons.psychology_alt_rounded,
                    value: model.modelLoaded
                        ? '${model.labels.length} labels'
                        : 'Loading',
                    label: 'AI model',
                    color: scheme.tertiary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source, ClassificationModel model) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      imageQuality: 85,
    );
    if (picked != null) {
      await model.setImage(File(picked.path));
    }
  }
}

class _HeroPanel extends StatelessWidget {
  final File? imageFile;
  final bool busy;
  final Prediction? topPrediction;

  const _HeroPanel({
    required this.imageFile,
    required this.busy,
    required this.topPrediction,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AspectRatio(
      aspectRatio: 0.92,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              scheme.primary.withValues(alpha: 0.90),
              const Color(0xFF163B2A),
              scheme.tertiary.withValues(alpha: 0.82),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: scheme.primary.withValues(alpha: 0.16),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.10)),
                    child: imageFile == null
                        ? const _EmptyScannerState()
                        : Image.file(imageFile!, fit: BoxFit.cover),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              top: 24,
              child: Row(
                children: [
                  const Icon(Icons.document_scanner_rounded,
                      color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    busy ? 'Analyzing material' : 'Smart waste scan',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 24,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: busy
                    ? const _GlassCaption(
                        icon: Icons.bolt_rounded,
                        title: 'Reading pixels...',
                        subtitle:
                            'The TensorFlow Lite model is checking the object.',
                      )
                    : topPrediction == null
                        ? const _GlassCaption(
                            icon: Icons.add_a_photo_rounded,
                            title: 'Drop in a waste item',
                            subtitle:
                                'Use a clear photo with one object in frame.',
                          )
                        : _GlassCaption(
                            icon: Icons.recycling_rounded,
                            title: topPrediction!.label.toUpperCase(),
                            subtitle:
                                '${(topPrediction!.confidence * 100).toStringAsFixed(1)}% confidence',
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyScannerState extends StatelessWidget {
  const _EmptyScannerState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 82,
            width: 82,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
            ),
            child: const Icon(
              Icons.recycling_rounded,
              color: Colors.white,
              size: 46,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Pick or capture an item',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassCaption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _GlassCaption({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey(title),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.34),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.82)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PickButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _PickButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      icon: Icon(icon),
      label: Text(label),
      onPressed: onPressed,
    );
  }
}

class _StatusPill extends StatelessWidget {
  final bool loaded;
  final bool busy;

  const _StatusPill({required this.loaded, required this.busy});

  @override
  Widget build(BuildContext context) {
    final color = busy
        ? Theme.of(context).colorScheme.secondary
        : loaded
            ? Theme.of(context).colorScheme.primary
            : Colors.grey;
    final label = busy
        ? 'Scanning'
        : loaded
            ? 'Model ready'
            : 'Loading';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.memory_rounded, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBanner extends StatelessWidget {
  final String message;

  const _MessageBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: scheme.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: scheme.onErrorContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _MetricTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE3E8DF)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
