import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart' as tfl;
import 'package:flutter/services.dart' show rootBundle;
import '../services/history_service.dart';

class Prediction {
  final String label;
  final double confidence;
  const Prediction({required this.label, required this.confidence});
}

class ClassificationModel extends ChangeNotifier {
  final int inputSize = 224;
  late final List<String> labels;
  tfl.Interpreter? _interpreter;
  final HistoryService _historyService = HistoryService();

  bool modelLoaded = false;
  bool busy = false;
  String? errorMessage;

  File? imageFile;
  List<Prediction> predictions = const [];

  ClassificationModel() {
    _init();
  }

  Future<void> _init() async {
    try {
      final options = tfl.InterpreterOptions();
      _interpreter = await tfl.Interpreter.fromAsset(
        'assets/model.tflite',
        options: options,
      );
      final labelsStr = await rootBundle.loadString('assets/labels.txt');
      labels = labelsStr
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      modelLoaded = true;
      errorMessage = null;
      notifyListeners();
    } catch (error) {
      modelLoaded = false;
      labels = const [];
      errorMessage =
          'AI model could not be loaded. Check assets/model.tflite and labels.txt.';
      _interpreter?.close();
      _interpreter = null;
      notifyListeners();
    }
  }

  Future<void> setImage(File file) async {
    imageFile = file;
    predictions = const [];
    errorMessage = null;
    notifyListeners();
  }

  Future<void> classify() async {
    if (!modelLoaded || _interpreter == null || imageFile == null) {
      errorMessage = modelLoaded
          ? 'Pick an image before classifying.'
          : 'The AI model is still loading. Try again in a moment.';
      notifyListeners();
      return;
    }

    busy = true;
    predictions = const [];
    errorMessage = null;
    notifyListeners();

    try {
      final input = await _preprocessImage(imageFile!);
      final output =
          List.filled(labels.length, 0.0).reshape([1, labels.length]);
      _interpreter!.run(input, output);
      final probs = List<double>.from(
        (output.first as List).map((e) => (e as num).toDouble()),
      );
      final items = <Prediction>[];
      for (int i = 0; i < probs.length && i < labels.length; i++) {
        items.add(Prediction(label: labels[i], confidence: probs[i]));
      }
      items.sort((a, b) => b.confidence.compareTo(a.confidence));
      predictions = items;

      if (items.isNotEmpty && items.first.confidence > 0.1) {
        await _historyService.addToHistory(
          ClassificationHistory(
            label: items.first.label,
            confidence: items.first.confidence,
            timestamp: DateTime.now(),
            imagePath: imageFile?.path,
          ),
        );
      }
    } catch (error) {
      predictions = const [];
      errorMessage =
          'Classification failed. Try another image with the object centered.';
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<List<List<List<List<double>>>>> _preprocessImage(File file) async {
    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw Exception('Invalid image');
    }
    final resized =
        img.copyResize(decoded, width: inputSize, height: inputSize);
    final input = List.generate(
      1,
      (_) => List.generate(
        inputSize,
        (_) => List.generate(
          inputSize,
          (_) => List.filled(3, 0.0),
        ),
      ),
    );
    for (int y = 0; y < inputSize; y++) {
      for (int x = 0; x < inputSize; x++) {
        final pixel = resized.getPixel(x, y);
        input[0][y][x][0] = img.getRed(pixel) / 255.0;
        input[0][y][x][1] = img.getGreen(pixel) / 255.0;
        input[0][y][x][2] = img.getBlue(pixel) / 255.0;
      }
    }
    return input;
  }

  @override
  void dispose() {
    _interpreter?.close();
    super.dispose();
  }
}
