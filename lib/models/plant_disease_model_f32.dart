import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart'; // compute()
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class _PreprocessArgs {
  final Uint8List bytes;
  final bool normalize01;
  const _PreprocessArgs(this.bytes, this.normalize01);
}

/// background isolate
Float32List _preprocessBytesToF32(_PreprocessArgs args) {
  const inputSize = 224;

  final decoded = img.decodeImage(args.bytes);
  if (decoded == null) {
    throw Exception("Invalid image / decode failed");
  }

  final resized = img.copyResize(
    decoded,
    width: inputSize,
    height: inputSize,
    interpolation: img.Interpolation.linear,
  );

  final input = Float32List(inputSize * inputSize * 3);
  int idx = 0;

  for (int y = 0; y < inputSize; y++) {
    for (int x = 0; x < inputSize; x++) {
      final p = resized.getPixel(x, y);

      if (args.normalize01) {
        // 0..1
        input[idx++] = p.r / 255.0;
        input[idx++] = p.g / 255.0;
        input[idx++] = p.b / 255.0;
      } else {
        // ✅ working app-এর মতো: 0..255 float
        input[idx++] = p.r.toDouble();
        input[idx++] = p.g.toDouble();
        input[idx++] = p.b.toDouble();
      }
    }
  }

  return input;
}

class PlantDiseaseModelF32 {
  static const String _modelPath =
      'assets/models/plant_disease_effnetb0_float32.tflite';
  static const String _labelsPath = 'assets/models/labels.txt';

  static const int _inputSize = 224;
  static const int _numClasses = 20;

  Interpreter? _interpreter;
  List<String> _labels = [];
  bool _isLoaded = false;

  /// ✅ IMPORTANT: আপনার working app অনুযায়ী default false
  /// false => 0..255 float
  /// true  => 0..1 float
  final bool normalize01;

  PlantDiseaseModelF32({this.normalize01 = false});

  bool get isLoaded => _isLoaded && _interpreter != null;

  Future<void> init() async {
    try {
      final labelText = await rootBundle.loadString(_labelsPath);
      _labels = labelText
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      final options = InterpreterOptions()..threads = 4;
      _interpreter = await Interpreter.fromAsset(_modelPath, options: options);

      _isLoaded = true;

      print('Loaded ${_labels.length} labels');
      print('Model loaded successfully');
      print('Input shape: ${_interpreter!.getInputTensor(0).shape}');
      print('Input type : ${_interpreter!.getInputTensor(0).type}');
      print('Output shape: ${_interpreter!.getOutputTensor(0).shape}');
      print('Output type : ${_interpreter!.getOutputTensor(0).type}');
      print('normalize01: $normalize01');
    } catch (e) {
      _isLoaded = false;
      print('Error initializing model: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> predict(Uint8List imageBytes) async {
    if (!isLoaded) throw Exception("Model not loaded. Call init() first.");

    // ✅ Heavy preprocessing in background isolate
    final input = await compute(
      _preprocessBytesToF32,
      _PreprocessArgs(imageBytes, normalize01),
    );

    final output = List.filled(_numClasses, 0.0).reshape([1, _numClasses]);

    _interpreter!.run(
      input.reshape([1, _inputSize, _inputSize, 3]),
      output,
    );

    final scores = (output[0] as List).cast<double>();
    final probs = _softmax(scores);

    int maxIdx = 0;
    double maxProb = probs[0];
    for (int i = 1; i < probs.length; i++) {
      if (probs[i] > maxProb) {
        maxProb = probs[i];
        maxIdx = i;
      }
    }

    final safeLabels =
    _labels.isNotEmpty ? _labels : List.generate(_numClasses, (i) => 'Class $i');
    final predictedLabel =
    (maxIdx < safeLabels.length) ? safeLabels[maxIdx] : 'Unknown';

    // Top-3 (debug/optional)
    final indices = List<int>.generate(probs.length, (i) => i)
      ..sort((a, b) => probs[b].compareTo(probs[a]));

    final topResults = <Map<String, dynamic>>[];
    for (int i = 0; i < 3; i++) {
      final idx = indices[i];
      topResults.add({
        'label': (idx < safeLabels.length) ? safeLabels[idx] : 'Class $idx',
        'confidence': probs[idx],
        'rawScore': scores[idx],
      });
    }

    return {
      'predictedLabel': predictedLabel,
      'confidence': maxProb,
      'topResults': topResults,
      'rawScores': scores,
      'probabilities': probs,
    };
  }

  /// ✅ Clean UI output
  Future<({String label, double confidence})> predictSimple(
      Uint8List imageBytes) async {
    final r = await predict(imageBytes);
    final label = (r['predictedLabel'] ?? 'Unknown').toString();
    final conf = (r['confidence'] as num?)?.toDouble() ?? 0.0;
    return (label: label, confidence: conf);
  }

  List<double> _softmax(List<double> logits) {
    final maxLogit = logits.reduce((a, b) => a > b ? a : b);
    final exps = logits.map((x) => math.exp(x - maxLogit)).toList();
    final sum = exps.reduce((a, b) => a + b);
    return exps.map((v) => v / sum).toList();
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _isLoaded = false;
  }
}