import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import '../services/speech_service.dart';
import '../utils/app_language.dart';

import 'camera_screen.dart';
import 'vision_assist_screen.dart';
import 'navigation_screen.dart';
import 'emergency_screen.dart';
import 'home_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
class VoiceAssistantScreen extends StatefulWidget {
  const VoiceAssistantScreen({super.key});

  @override
  State<VoiceAssistantScreen> createState() => _VoiceAssistantScreenState();
}

class _VoiceAssistantScreenState extends State<VoiceAssistantScreen> {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();

  bool _isListening = false;
  String _text = "Tap the microphone and start speaking";

  @override
  void initState() {
    super.initState();
    _initTts();


  }

  Future<void> _initTts() async {
    await _tts.setLanguage("en-US");
    await _tts.setSpeechRate(0.5);

    _tts.setCompletionHandler(() {
      _listen();
    });

    await _tts.speak("Hello! I am Drishti AI. How can I help you today?");
  }

  Future<void> _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize();

      if (available) {
        setState(() => _isListening = true);

        _speech.listen(
          localeId: AppLanguage.currentLanguage,
          onResult: (result) async{
            setState(() {
              _text = result.recognizedWords;
            });

            if (result.finalResult) {
              await _handleCommand(result.recognizedWords);
            }
          },
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  Future<void> _speak() async {
    if (_text.isNotEmpty) {
      await _tts.speak(_text);
    }
  }
  Future<void> _speakAndNavigate(
      String message,
      Widget screen,
      ) async {
    await _tts.speak(message);

    _tts.setCompletionHandler(() {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => screen),
      );

      _tts.setCompletionHandler(() {});
    });
  }
  Future<void> _handleCommand(String command) async {
    command = command.toLowerCase();
    await FirebaseFirestore.instance.collection("voice_commands").add({
      "command": command,
      "language": AppLanguage.currentLanguage,
      "timestamp": FieldValue.serverTimestamp(),
    });

    if (command.contains("camera")) {
      _speakAndNavigate(
        "Opening camera",
        const CameraScreen(),
      );
    } else if (command.contains("vision")) {
      _speakAndNavigate(
        "Opening vision assistant",
        const VisionAssistScreen(),
      );
    } else if (command.contains("navigation")) {
      _speakAndNavigate(
        "Opening navigation",
        const NavigationScreen(),
      );
    } else if (command.contains("emergency") ||
        command.contains("sos")) {
      _speakAndNavigate(
        "Opening emergency services",
        const EmergencyScreen(),
      );
    } else if (command.contains("home")) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
            (route) => false,
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Voice Assistant 🎤"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.mic,
              size: 100,
              color: Colors.indigo,
            ),

            const SizedBox(height: 30),

            Text(
              _text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22),
            ),

            const SizedBox(height: 40),

            ElevatedButton.icon(
              onPressed: _listen,
              icon: Icon(
                _isListening ? Icons.stop : Icons.mic,
              ),
              label: Text(
                _isListening ? "Stop Listening" : "Start Listening",
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: _speak,
              icon: const Icon(Icons.volume_up),
              label: const Text("Speak Text"),
            ),
          ],
        ),
      ),
    );
  }
}
