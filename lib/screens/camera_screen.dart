import '../services/speech_service.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';


class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final ImagePicker _picker = ImagePicker();
  final SpeechService _speech = SpeechService();
  String detectedText = "No text detected.";

  Future<void> _captureAndRead() async {
    final XFile? image =
    await _picker.pickImage(source: ImageSource.camera);

    if (image == null) return;

    final inputImage = InputImage.fromFile(File(image.path));
    final textRecognizer = TextRecognizer();
    final RecognizedText recognizedText =
    await textRecognizer.processImage(inputImage);

    setState(() {
      detectedText = recognizedText.text.isEmpty
          ? "No text found."
          : recognizedText.text;
    });

    await _speech.speak(detectedText);

    textRecognizer.close();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Camera OCR"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ElevatedButton.icon(
              onPressed: _captureAndRead,
              icon: const Icon(Icons.camera_alt),
              label: const Text("Open Camera"),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  detectedText,
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


