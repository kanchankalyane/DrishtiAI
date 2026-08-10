import 'dart:math';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';

import 'detector_view.dart';
import 'object_detector_painter.dart';

class ObjectDetectorView extends StatefulWidget {
  @override
  State<ObjectDetectorView> createState() => _ObjectDetectorViewState();
}

class _ObjectDetectorViewState extends State<ObjectDetectorView> {
  late ObjectDetector _objectDetector;
  bool _canProcess = true;
  bool _isBusy = false;
  CustomPaint? _customPaint;
  String? _text;
  var _cameraLensDirection = CameraLensDirection.back;

  // TTS and Logic Variables
  final FlutterTts _flutterTts = FlutterTts();
  String _lastSpokenObject = "";
  DateTime _lastSpeechTime = DateTime.now();
  final int _speechIntervalThreshold = 3000;

  // Mapping generic ML Kit labels to user-friendly names
  final Map<String, String> _labelMap = {
    'Home goods': 'Furniture',
    'Fashion goods': 'Clothes',
    'Food': 'Food item',
    'Kitchenware': 'Utensil',
    'Packaged goods': 'Package',
    'Electronic goods': 'Electronic device',
    'Place': 'Doorway',
  };

  @override
  void initState() {
    super.initState();
    _initializeDetector();
    _initializeTts();
  }

  void _initializeTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
  }

  void _initializeDetector() {
    final options = ObjectDetectorOptions(
      mode: DetectionMode.stream,
      classifyObjects: true,
      multipleObjects: true,
    );
    _objectDetector = ObjectDetector(options: options);
  }

  @override
  void dispose() {
    _canProcess = false;
    _objectDetector.close();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetectorView(
      title: 'Vision Assist',
      customPaint: _customPaint,
      text: _text,
      onImage: _processImage,
      initialCameraLensDirection: _cameraLensDirection,
      onCameraLensDirectionChanged: (value) => _cameraLensDirection = value,
    );
  }

  Future<void> _processImage(InputImage inputImage) async {
    if (!_canProcess || _isBusy) return;
    _isBusy = true;

    final allObjects = await _objectDetector.processImage(inputImage);

    if (inputImage.metadata?.size != null && inputImage.metadata?.rotation != null) {
      final Size imgSize = inputImage.metadata!.size;

      // 1. Filter: Confidence > 70% and Ignore Tiny Boxes (< 2% of screen area)
      List<DetectedObject> filtered = allObjects.where((obj) {
        final double areaRatio = (obj.boundingBox.width * obj.boundingBox.height) / (imgSize.width * imgSize.height);
        final bool isHighConfidence = obj.labels.any((l) => l.confidence >= 0.70);
        return isHighConfidence && areaRatio > 0.02;
      }).toList();

      // 2. Remove duplicates using Non-Maximum Suppression (IoU)
      List<DetectedObject> nmsObjects = _performNMS(filtered);

      // 3. Sort by Area (Largest = Closest)
      nmsObjects.sort((a, b) => (b.boundingBox.width * b.boundingBox.height)
          .compareTo(a.boundingBox.width * a.boundingBox.height));

      // 4. Show only the Top 3 largest objects visually
      final List<DetectedObject> top3Objects = nmsObjects.take(3).toList();

      final painter = ObjectDetectorPainter(
        top3Objects,
        imgSize,
        inputImage.metadata!.rotation,
        _cameraLensDirection,
      );
      _customPaint = CustomPaint(painter: painter);

      // 5. Speak only the closest (largest) object
      if (top3Objects.isNotEmpty) {
        _speakClosestObject(top3Objects.first, imgSize);
      }
    }

    _isBusy = false;
    if (mounted) setState(() {});
  }

  /// Implementation of Non-Maximum Suppression to remove overlapping duplicate boxes
  List<DetectedObject> _performNMS(List<DetectedObject> objects) {
    if (objects.isEmpty) return [];

    // Sort by confidence descending
    objects.sort((a, b) {
      final confA = a.labels.isNotEmpty ? a.labels.first.confidence : 0.0;
      final confB = b.labels.isNotEmpty ? b.labels.first.confidence : 0.0;
      return confB.compareTo(confA);
    });

    List<DetectedObject> selected = [];
    List<DetectedObject> remaining = List.from(objects);

    while (remaining.isNotEmpty) {
      final best = remaining.removeAt(0);
      selected.add(best);

      remaining.removeWhere((next) {
        final iou = _calculateIoU(best.boundingBox, next.boundingBox);
        return iou > 0.5; // Threshold for overlap
      });
    }
    return selected;
  }

  double _calculateIoU(Rect a, Rect b) {
    final intersection = a.intersect(b);
    if (intersection.width <= 0 || intersection.height <= 0) return 0.0;
    final intersectionArea = intersection.width * intersection.height;
    final unionArea = (a.width * a.height) + (b.width * b.height) - intersectionArea;
    return intersectionArea / unionArea;
  }

  void _speakClosestObject(DetectedObject object, Size imageSize) {
    if (object.labels.isEmpty) return;

    final label = object.labels.reduce((a, b) => a.confidence > b.confidence ? a : b);
    final String objectName = _labelMap[label.text] ?? label.text;

    // Direction calculation
    final double centerX = object.boundingBox.center.dx;
    final double section = imageSize.width / 3;
    String direction = centerX < section ? "on your left" : (centerX < section * 2 ? "in front of you" : "on your right");

    // Distance calculation
    final double areaRatio = (object.boundingBox.width * object.boundingBox.height) / (imageSize.width * imageSize.height);
    String distance = areaRatio > 0.15 ? "very near" : (areaRatio > 0.08 ? "near" : "far");

    final String announcement = "$objectName, $distance, $direction";
    final DateTime now = DateTime.now();

    if (objectName != _lastSpokenObject || now.difference(_lastSpeechTime).inMilliseconds > _speechIntervalThreshold) {
      _flutterTts.speak(announcement);
      _lastSpokenObject = objectName;
      _lastSpeechTime = now;
    }
  }
}