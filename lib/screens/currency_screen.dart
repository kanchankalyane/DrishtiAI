import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:image_picker/image_picker.dart';

import '../services/currency_ai_service.dart';

class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({super.key});

  @override
  State<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  File? _image;

  String _result = "";

  bool _isLoading = false;

  final FlutterTts flutterTts = FlutterTts();

  final CurrencyAIService aiService = CurrencyAIService();

  Future<void> _speak(String text) async {
    await flutterTts.speak(text);
  }

  Future<void> _openCamera() async {
    final picker = ImagePicker();

    final XFile? photo = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 100,
    );

    if (photo == null) return;

    setState(() {
      _image = File(photo.path);
      _isLoading = true;
      _result = "";
    });

    try {
      final prediction = await aiService.detectCurrency(_image!);

      setState(() {
        _result = prediction;
        _isLoading = false;
      });

      if (prediction == "UNKNOWN") {
        await _speak("Unable to identify the currency note.");
      } else {
        await _speak("Detected $prediction rupees");
      }
    } catch (e) {
      print(e);

      setState(() {
        _result = "Error";
        _isLoading = false;
      });

      await _speak("Something went wrong.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Currency Recognition"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: _image == null
                    ? const Text(
                  "Capture a currency note",
                  style: TextStyle(fontSize: 20),
                )
                    : Image.file(_image!),
              ),
            ),

            if (_isLoading)
              const CircularProgressIndicator(),

            const SizedBox(height: 20),

            Text(
              _result.isEmpty ? "" : "Detected: ₹$_result",
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _openCamera,
                icon: const Icon(Icons.camera_alt),
                label: const Text("Open Camera"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}