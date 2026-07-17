import 'package:flutter_tts/flutter_tts.dart';

class SpeechService {
  final FlutterTts _tts = FlutterTts();

  Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;

    if (RegExp(r'[\u0900-\u097F]').hasMatch(text)) {
      // Hindi / Marathi
      await _tts.setLanguage("hi-IN");
    } else {
      // English
      await _tts.setLanguage("en-US");
    }

    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(0.45);

    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _tts.stop();
  }
}