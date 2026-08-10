import 'package:flutter/material.dart';
import 'package:torch_light/torch_light.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;


class TorchScreen extends StatefulWidget {
  const TorchScreen({super.key});

  @override
  State<TorchScreen> createState() => _TorchScreenState();
}

class _TorchScreenState extends State<TorchScreen> {
  bool isOn = false;
  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();

  bool _isListening = false;@override
  void initState() {
    super.initState();
    _tts.setSpeechRate(0.45);
    _tts.setLanguage("en-US");
  }



  Future<void> toggleTorch() async {
    try {
      if (isOn) {
        await TorchLight.disableTorch();
        await _tts.speak("Torch turned off");
      } else {
        await TorchLight.enableTorch();
        await _tts.speak("Torch turned on");
      }

      setState(() {
        isOn = !isOn;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Torch not available: $e")),
      );
    }
  }
  Future<void> _listen() async {
    bool available = await _speech.initialize();

    if (!available) return;

    setState(() {
      _isListening = true;
    });

    _speech.listen(
      onResult: (result) async {
        String command = result.recognizedWords.toLowerCase();

        if (result.finalResult) {
          await _speech.stop();

          setState(() {
            _isListening = false;
          });

          // TURN ON
          if ((command.contains("turn on torch") ||
              command.contains("torch on") ||
              command.contains("flashlight on") ||
              command.contains("टॉर्च चालू") ||
              command.contains("torch chalu")) &&
              !isOn) {
            await toggleTorch();
          }

          // TURN OFF
          else if ((command.contains("turn off torch") ||
              command.contains("torch off") ||
              command.contains("flashlight off") ||
              command.contains("टॉर्च बंद") ||
              command.contains("torch band")) &&
              isOn) {
            await toggleTorch();
          }
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Torch"),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: toggleTorch,
              icon: Icon(isOn ? Icons.flash_off : Icons.flash_on),
              label: Text(isOn ? "Turn OFF Torch" : "Turn ON Torch"),
            ),

            const SizedBox(height: 20),

            FloatingActionButton(
              onPressed: _listen,
              child: Icon(
                _isListening ? Icons.mic : Icons.mic_none,
              ),
            ),
          ],
        ),
      ),
    );
  }
}