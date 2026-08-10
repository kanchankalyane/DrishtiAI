import 'package:speech_to_text/speech_to_text.dart';

class VoiceCommandService {
  static final SpeechToText _speech = SpeechToText();

  static Future<bool> initialize() async {
    return await _speech.initialize();
  }

  static Future<void> listen(Function(String) onResult) async {
    await _speech.listen(
      onResult: (result) {
        if (result.finalResult) {
          onResult(result.recognizedWords.toLowerCase());
        }
      },
    );
  }

  static Future<void> stop() async {
    await _speech.stop();
  }
}