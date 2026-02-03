import 'dart:io';
import 'dart:math'; // For min()
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class MLService {
  Interpreter? _interpreter;
  List<String>? _labels;

  // ⚙️ CONFIG (Matches your Python)
  static const double CONFIDENCE_THRESHOLD = 0.75;
  static const double MARGIN_THRESHOLD =
      0.15; // If Top1 and Top2 are too close, it's uncertain

  Future<void> loadModel() async {
    try {
      final options = InterpreterOptions();
      _interpreter = await Interpreter.fromAsset(
        'assets/model.tflite',
        options: options,
      );

      final labelData = await rootBundle.loadString('assets/labels.txt');
      _labels = labelData.split('\n').where((s) => s.isNotEmpty).toList();

      print("✅ Model & Labels Loaded Successfully");
    } catch (e) {
      print("❌ Error loading model: $e");
    }
  }

  Future<Map<String, dynamic>?> classifyImage(File imageFile) async {
    if (_interpreter == null || _labels == null) {
      print("⚠️ Model not loaded yet");
      return null;
    }

    try {
      // 1. Read Image
      final imageData = imageFile.readAsBytesSync();
      img.Image? originalImage = img.decodeImage(imageData);

      if (originalImage == null) return null;

      // ✂️ STEP 2: CENTER CROP (Crucial for Aspect Ratio!)
      // This stops the image from looking "squashed" like a square
      int size = min(originalImage.width, originalImage.height);
      int x = (originalImage.width - size) ~/ 2;
      int y = (originalImage.height - size) ~/ 2;

      img.Image croppedImage = img.copyCrop(
        originalImage,
        x: x,
        y: y,
        width: size,
        height: size,
      );

      // 📏 STEP 3: RESIZE TO 224x224
      img.Image resizedImage = img.copyResize(
        croppedImage,
        width: 224,
        height: 224,
      );

      // 🧪 STEP 4: NORMALIZE (0-255 -> 0.0-1.0)
      var input = _imageToByteListFloat32(resizedImage, 224, 0.0, 255.0);

      // 🧠 STEP 5: INFERENCE
      var output = List.filled(
        1 * _labels!.length,
        0.0,
      ).reshape([1, _labels!.length]);
      _interpreter!.run(input, output);

      // 📊 STEP 6: PROCESS RESULTS (Top 1 & Top 2)
      List<double> probabilities = List<double>.from(output[0]);

      // Create a list of Map to sort easily: [{index: 0, prob: 0.1}, ...]
      List<Map<int, double>> sortedProbs = [];
      for (int i = 0; i < probabilities.length; i++) {
        sortedProbs.add({i: probabilities[i]});
      }

      // Sort Descending (Highest confidence first)
      sortedProbs.sort((a, b) => b.values.first.compareTo(a.values.first));

      // Get Top 1
      int top1Index = sortedProbs[0].keys.first;
      double top1Conf = sortedProbs[0].values.first;
      String label = _labels![top1Index].trim();

      // Get Top 2 (for Margin Calculation)
      double top2Conf = (sortedProbs.length > 1)
          ? sortedProbs[1].values.first
          : 0.0;
      double margin = top1Conf - top2Conf;

      print(
        "🧠 Prediction: $label | Conf: ${top1Conf.toStringAsFixed(2)} | Margin: ${margin.toStringAsFixed(2)}",
      );

      // 🛡️ STEP 7: ADVANCED DECISION LOGIC

      // A. If model explicitly says "not_waste"
      if (label == 'not_waste') {
        return {'isWaste': false, 'label': 'not_waste', 'confidence': top1Conf};
      }

      // B. Uncertainty Check (Threshold OR Margin)
      // If confidence is low OR the model is confused between two items (low margin)
      if (top1Conf < CONFIDENCE_THRESHOLD || margin < MARGIN_THRESHOLD) {
        return {
          'isWaste': false,
          'label': 'uncertain', // Triggers the Orange Warning Card
          'confidence': top1Conf,
        };
      }

      // C. Success!
      return {'isWaste': true, 'label': label, 'confidence': top1Conf};
    } catch (e) {
      print("❌ Inference Error: $e");
      return null;
    }
  }

  // Normalization Helper
  Object _imageToByteListFloat32(
    img.Image image,
    int inputSize,
    double mean,
    double std,
  ) {
    var convertedBytes = Float32List(1 * inputSize * inputSize * 3);
    var buffer = Float32List.view(convertedBytes.buffer);
    int pixelIndex = 0;

    for (var i = 0; i < inputSize; i++) {
      for (var j = 0; j < inputSize; j++) {
        var pixel = image.getPixel(j, i);
        buffer[pixelIndex++] = (pixel.r.toDouble() - mean) / std;
        buffer[pixelIndex++] = (pixel.g.toDouble() - mean) / std;
        buffer[pixelIndex++] = (pixel.b.toDouble() - mean) / std;
      }
    }
    return convertedBytes.reshape([1, inputSize, inputSize, 3]);
  }
}
