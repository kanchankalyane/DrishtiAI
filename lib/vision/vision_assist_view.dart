import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';

import 'detector_view.dart';
import 'vision_assist_painter.dart';

class VisionAssistView extends StatefulWidget {
  @override
  State<VisionAssistView> createState() => _VisionAssistViewState();
}

class _VisionAssistViewState extends State<VisionAssistView> {
  // Detectors
  late FaceDetector _faceDetector;
  late ObjectDetector _objectDetector;
  int _faceFrameCount = 0;
  bool _canProcess = true;
  bool _isBusy = false;
  CustomPaint? _customPaint;
  var _cameraLensDirection = CameraLensDirection.back;

  // TTS & Logic Variables
  final FlutterTts _flutterTts = FlutterTts();
  String _lastSpokenMessage = "";
  DateTime _lastSpeechTime = DateTime.now().subtract(const Duration(seconds: 3));
  final int _speechIntervalThreshold = 3000; // 3 Seconds

  // Object Label Mapping
  final Map<String, String> _labelMap = {
    'Home goods': 'Furniture',
    'Fashion goods': 'Clothes',
    'Kitchenware': 'Utensil',
    'Electronic goods': 'Electronic Device',
    'Packaged goods': 'Package',
    'Place': 'Door',
    'Food': 'Food Item',
    'Plant': 'Plant',
  };

  @override
  void initState() {
    super.initState();
    _initializeDetectors();
    _initTts();
  }

  void _initTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
  }

  void _initializeDetectors() {
    // Face Detector accurate mode
    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(performanceMode: FaceDetectorMode.accurate),
    );

    // Object Detector stream mode
    _objectDetector = ObjectDetector(
      options: ObjectDetectorOptions(
        mode: DetectionMode.stream,
        classifyObjects: true,
        multipleObjects: true,
      ),
    );
  }

  @override
  void dispose() {
    _canProcess = false;
    _faceDetector.close();
    _objectDetector.close();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetectorView(
      title: 'Vision Assist',
      customPaint: _customPaint,
      onImage: _processImage,
      initialCameraLensDirection: _cameraLensDirection,
      onCameraLensDirectionChanged: (value) => _cameraLensDirection = value,
    );
  }

  Future<void> _processImage(InputImage inputImage) async {
    if (!_canProcess || _isBusy) return;
    _isBusy = true;

    // 1. Run both detectors in parallel for performance
    final results = await Future.wait([
      _faceDetector.processImage(inputImage),
      _objectDetector.processImage(inputImage),
    ]);

    List<Face> faces = results[0] as List<Face>;
    List<DetectedObject> objects =
    results[1] as List<DetectedObject>;

    if (inputImage.metadata?.size != null && inputImage.metadata?.rotation != null) {
      final imgSize = inputImage.metadata!.size;
      faces = faces.where((face) {
        return _getAreaRatio(face.boundingBox, imgSize) > 0.02;
      }).toList();

      if (faces.isNotEmpty) {
        _faceFrameCount = (_faceFrameCount + 1).clamp(0, 5);
      } else {
        _faceFrameCount = 0;
      }

      // 2. Filter Objects (Confidence > 70% and NMS)
      List<DetectedObject> filteredObjects = _processObjects(objects, imgSize);

      // 3. Update Visuals
      final painter = VisionAssistPainter(
        faces,
        filteredObjects,
        imgSize,
        inputImage.metadata!.rotation,
        _cameraLensDirection,
      );
      _customPaint = CustomPaint(painter: painter);

      // 4. Priority Speech Logic
      final confirmedFaces =
      _faceFrameCount >= 3 ? faces : <Face>[];

      _handleSpeech(
        confirmedFaces,
        filteredObjects,
        imgSize,
      );
    }

    _isBusy = false;
    if (mounted) setState(() {});
  }

  List<DetectedObject> _processObjects(List<DetectedObject> objects, Size imgSize) {
    // Basic filter: Confidence and Min Size
    List<DetectedObject> filtered = objects.where((obj) {
      final hasConfidence = obj.labels.any((l) => l.confidence >= 0.50);
      final areaRatio = (obj.boundingBox.width * obj.boundingBox.height) / (imgSize.width * imgSize.height);
      return hasConfidence && areaRatio > 0.01;
    }).toList();

    // Perform Non-Maximum Suppression (IoU) to remove duplicate boxes
    return _performNMS(filtered);
  }
  Future<void> _handleSpeech(
      List<Face> faces,
      List<DetectedObject> objects,
      Size imgSize,
      ) async {
    String personMessage = "";
    String objectMessage = "";
    String currentMessage = "";

    // ---------- FACE ----------
    if (faces.isNotEmpty) {
      if (faces.length > 1) {
        personMessage =
        faces.length == 2 ? "Two people ahead." : "Multiple people ahead.";
      } else {
        final face = faces.first;
        final direction = _getDirection(face.boundingBox, imgSize);
        final ratio = _getAreaRatio(face.boundingBox, imgSize);

        if (ratio > 0.18) {
          personMessage = "Person very close.";
        } else {
          personMessage = "Person $direction.";
        }
      }
    }

    // ---------- OBJECT ----------
    if (objects.isNotEmpty) {
      objects.sort(
            (a, b) => _getAreaRatio(b.boundingBox, imgSize)
            .compareTo(_getAreaRatio(a.boundingBox, imgSize)),
      );

      DetectedObject? obj;

      for (final object in objects) {
        bool overlapsFace = false;

        for (final face in faces) {
          final intersection = object.boundingBox.intersect(face.boundingBox);

          if (intersection.width > 0 && intersection.height > 0) {
            overlapsFace = true;
            break;
          }
        }

        if (!overlapsFace) {
          obj = object;
          break;
        }
      }

      if (obj == null) {
        obj = objects.first;
      }

      if (obj.labels.isNotEmpty) {
        final label = obj.labels.reduce(
              (a, b) => a.confidence > b.confidence ? a : b,
        );

        String name = label.text;

        if (label.text.toLowerCase().contains("home")) {
          name = "Furniture";
        } else if (label.text.toLowerCase().contains("fashion")) {
          name = "Clothes";
        } else if (label.text.toLowerCase().contains("kitchen")) {
          name = "Utensil";
        } else if (label.text.toLowerCase().contains("electronic")) {
          name = "Electronic Device";
        } else if (label.text.toLowerCase().contains("place")) {
          name = "Door";
        } else if (label.text.toLowerCase().contains("food")) {
          name = "Food Item";
        } else if (label.text.toLowerCase().contains("plant")) {
          name = "Plant";
        }
        final direction = _getDirection(obj.boundingBox, imgSize);

        objectMessage = "$name $direction.";
      }
    }

    if (personMessage.isNotEmpty && objectMessage.isNotEmpty) {
      currentMessage = "$personMessage $objectMessage";
    } else if (personMessage.isNotEmpty) {
      currentMessage = personMessage;
    } else if (objectMessage.isNotEmpty) {
      currentMessage = objectMessage;
    }

    if (currentMessage.isEmpty) return;

    final now = DateTime.now();
    final timePassed =
        now.difference(_lastSpeechTime).inMilliseconds >=
            _speechIntervalThreshold;

    if (currentMessage != _lastSpokenMessage || timePassed) {
      await _flutterTts.stop();
      await _flutterTts.speak(currentMessage);

      _lastSpokenMessage = currentMessage;
      _lastSpeechTime = now;
    }
  }
  String _getDirection(Rect rect, Size imgSize) {
    final normalizedX = rect.center.dx / imgSize.width;

    if (normalizedX < 0.35) {
      return "on your left";
    } else if (normalizedX > 0.65) {
      return "on your right";
    } else {
      return "in front of you";
    }
  }

  double _getAreaRatio(Rect rect, Size imgSize) {
    return (rect.width * rect.height) / (imgSize.width * imgSize.height);
  }

  List<DetectedObject> _performNMS(List<DetectedObject> objects) {
    if (objects.isEmpty) return [];
    objects.sort((a, b) => (b.labels.first.confidence).compareTo(a.labels.first.confidence));

    List<DetectedObject> selected = [];
    while (objects.isNotEmpty) {
      final best = objects.removeAt(0);
      selected.add(best);
      objects.removeWhere((next) {
        final intersection = best.boundingBox.intersect(next.boundingBox);
        if (intersection.width <= 0 || intersection.height <= 0) return false;
        final intersectionArea = intersection.width * intersection.height;
        final unionArea = (best.boundingBox.width * best.boundingBox.height) +
            (next.boundingBox.width * next.boundingBox.height) - intersectionArea;
        return (intersectionArea / unionArea) > 0.5;
      });
    }
    return selected;
  }
}