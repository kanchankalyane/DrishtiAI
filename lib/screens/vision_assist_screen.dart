import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'package:google_mlkit_commons/google_mlkit_commons.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class VisionAssistScreen extends StatefulWidget {
  const VisionAssistScreen({super.key});

  @override
  State<VisionAssistScreen> createState() => _VisionAssistScreenState();
}

class _VisionAssistScreenState extends State<VisionAssistScreen> {

CameraController? _cameraController;

late ObjectDetector _objectDetector;

late TextRecognizer _textRecognizer;

final FlutterTts _tts = FlutterTts();

Timer? _timer;

bool _cameraReady = false;

bool _processing = false;

String _status = "Starting camera...";

String _lastSpeech = "";