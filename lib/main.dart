import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'screens/home_screen.dart';
import 'screens/camera_screen.dart';
import 'screens/voice_screen.dart';
import 'screens/language_screen.dart';
import 'screens/vision_assist_screen.dart';
import 'screens/emergency_screen.dart';
import 'screens/navigation_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'utils/app_language.dart';
import 'screens/ai_chat_screen.dart';
import 'screens/currency_screen.dart';
import 'screens/torch_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const DrishtiAI());
}

class DrishtiAI extends StatelessWidget {
  const DrishtiAI({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DrishtiAI',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
      ),

      home: const SplashScreen(),
      routes: {
        '/language': (context) => const LanguageScreen(),
        '/home': (context) => const HomeScreen(),
      },
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Timer(
      const Duration(seconds: 3),
          () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const LanguageScreen(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF3949AB),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white24,
                  width: 2,
                ),
              ),
              child: const Icon(
                Icons.visibility,
                color: Colors.white,
                size: 90,
              ),
            ),
            SizedBox(height: 20),
            Text(
              "DrishtiAI",
              style: TextStyle(
                color: Colors.white,
                fontSize: 42,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),
            Text(
              "Helping Vision Beyond Sight",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}





class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FlutterTts flutterTts = FlutterTts();

  final stt.SpeechToText speech = stt.SpeechToText();

  bool isListening = false;
  String recognizedText = "";

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      startVoiceAssistant();
    });
  }

  Future<void> startVoiceAssistant() async {
    await flutterTts.setLanguage(AppLanguage.currentLanguage);
    await flutterTts.setSpeechRate(0.45);

    // Make Flutter wait until TTS finishes speaking
    await flutterTts.awaitSpeakCompletion(true);

    String text;

    if (AppLanguage.currentLanguage == "hi-IN") {
      text = "दृष्टि ए आई में आपका स्वागत है। मैं आपकी कैसे मदद कर सकती हूँ?";
    } else if (AppLanguage.currentLanguage == "mr-IN") {
      text = "दृष्टी ए आय मध्ये आपले स्वागत आहे। मी आपली कशी मदत करू शकते?";
    } else {
      text = "Welcome to Drishti AI. How may I help you?";
    }

    // Speak first
    await flutterTts.speak(text);

    // Small pause after speaking
    await Future.delayed(const Duration(milliseconds: 500));

    // Then start listening
    await startListening();
  }
  Future<void> startListening() async {
    if (isListening) return;

    bool available = await speech.initialize(
      onStatus: (status) {
        debugPrint("Speech status: $status");

        if (status == "done" || status == "notListening") {
          if (mounted) {
            setState(() {
              isListening = false;
            });
          }
        }
      },
      onError: (error) {
        debugPrint("Speech error: $error");

        if (mounted) {
          setState(() {
            isListening = false;
          });
        }
      },
    );

    if (!available) {
      debugPrint("Speech recognition is not available.");
      return;
    }

    if (mounted) {
      setState(() {
        isListening = true;
        recognizedText = "";
      });
    }

    await speech.listen(
      onResult: (result) {
        if (mounted) {
          setState(() {
            recognizedText = result.recognizedWords;
          });
        }

        debugPrint("Recognized: ${result.recognizedWords}");

        if (result.finalResult) {
          handleVoiceCommand(result.recognizedWords);
        }
      },
      localeId: AppLanguage.currentLanguage,
      listenFor: const Duration(seconds: 15),
      pauseFor: const Duration(seconds: 3),
    );
  }
  Future<void> handleVoiceCommand(String command) async {
    final text = command.toLowerCase().trim();

    await speech.stop();

    if (mounted) {
      setState(() {
        isListening = false;
      });
    }

    debugPrint("VOICE COMMAND: $text");

    if (text.contains("navigation") ||
        text.contains("navigate") ||
        text.contains("नॅव्हिगेशन") ||
        text.contains("नेविगेशन")) {

      await flutterTts.speak(
        "Opening navigation",
      );

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const NavigationScreen(),
        ),
      );

    } else if (text.contains("camera")) {

      await flutterTts.speak(
        "Opening camera",
      );

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CameraScreen(),
        ),
      );

    } else if (text.contains("emergency") ||
        text.contains("sos")) {

      await flutterTts.speak(
        "Opening emergency assistance",
      );

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const EmergencyScreen(),
        ),
      );

    } else {

      await flutterTts.speak(
        "I heard you say $command. This voice command will be connected to the appropriate feature soon.",
      );
    }
  }

  String _getDynamicGreeting() {
    final hour = DateTime
        .now()
        .hour;
    if (hour < 12) {
      return "Good Morning";
    } else if (hour < 17) {
      return "Good Afternoon";
    } else {
      return "Good Evening";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        toolbarHeight: 70,
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "👁️ Drishti AI",
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 24,
                color: Colors.white,
                letterSpacing: 0.8,
              ),
            ),
            SizedBox(height: 4),
            Text(
              "Helping Vision Beyond Sight",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: Colors.white70,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF161032),
              Color(0xFF22184C),
              Color(0xFF100C24),
            ],
          ),
        ),
        child: SafeArea(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Opacity(
                opacity: value.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, 15 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withOpacity(0.12),
                          Colors.white.withOpacity(0.04),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.18),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.25),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF7C4DFF).withOpacity(
                                        0.25),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: const Color(0xFFB388FF),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.visibility,
                                    size: 32,
                                    color: Colors.white,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.2),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.language,
                                        color: Color(0xFFB388FF),
                                        size: 16,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        AppLanguage.currentLanguage == "hi-IN"
                                            ? "हिन्दी"
                                            : AppLanguage.currentLanguage ==
                                            "mr-IN"
                                            ? "मराठी"
                                            : "English",
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              "${_getDynamicGreeting()},",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.white.withOpacity(0.75),
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              AppLanguage.getText("welcome"),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              AppLanguage.getText("subtitle"),
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.8),
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  _buildStatusChip("AI Online", true),
                                  const SizedBox(width: 8),
                                  _buildStatusChip("Voice Ready", true),
                                  const SizedBox(width: 8),
                                  _buildStatusChip("Firebase Connected", true),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.05,
                      children: [
                        featureCard(
                          context,
                          Icons.mic,
                          AppLanguage.getText("voice"),
                          VoiceAssistantScreen(),
                        ),
                        featureCard(
                          context,
                          Icons.camera_alt,
                          AppLanguage.getText("camera"),
                          CameraScreen(),
                        ),
                        featureCard(
                          context,
                          Icons.remove_red_eye,
                          AppLanguage.getText("vision"),
                          const VisionAssistScreen(),
                        ),
                        featureCard(
                          context,
                          Icons.smart_toy,
                          AppLanguage.getText("aichat"),
                          const AIChatScreen(),
                        ),
                        featureCard(
                          context,
                          Icons.currency_rupee,
                          AppLanguage.getText("currency"),
                          CurrencyScreen(),
                        ),
                        featureCard(
                          context,
                          Icons.navigation,
                          AppLanguage.getText("navigation"),
                          const NavigationScreen(),
                        ),
                        featureCard(
                          context,
                          Icons.sos,
                          AppLanguage.getText("emergency"),
                          const EmergencyScreen(),
                        ),
                        featureCard(
                          context,
                          Icons.flashlight_on,
                          AppLanguage.getText("torch"),
                          const TorchScreen(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String label, bool isOnline) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.25),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.12),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: isOnline ? const Color(0xFF00E676) : Colors.redAccent,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: (isOnline ? const Color(0xFF00E676) : Colors.redAccent)
                      .withOpacity(0.6),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget featureCard(BuildContext context,
      IconData icon,
      String title,
      Widget screen,) {
    final bool isEmergency = icon == Icons.sos;
    final Color accentColor =
    isEmergency ? const Color(0xFFFF5252) : const Color(0xFFB388FF);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isEmergency
              ? [
            const Color(0xFFFF5252).withOpacity(0.25),
            const Color(0xFFD32F2F).withOpacity(0.10),
          ]
              : [
            Colors.white.withOpacity(0.10),
            Colors.white.withOpacity(0.03),
          ],
        ),
        border: Border.all(
          color: isEmergency
              ? const Color(0xFFFF8A80).withOpacity(0.5)
              : Colors.white.withOpacity(0.15),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: isEmergency
                ? const Color(0xFFFF5252).withOpacity(0.15)
                : Colors.black.withOpacity(0.20),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              splashColor: accentColor.withOpacity(0.25),
              highlightColor: accentColor.withOpacity(0.15),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => screen),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isEmergency
                            ? const Color(0xFFFF5252).withOpacity(0.2)
                            : Colors.white.withOpacity(0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: accentColor.withOpacity(0.4),
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        icon,
                        color: isEmergency
                            ? const Color(0xFFFF8A80)
                            : const Color(0xFFE8EAF6),
                        size: 36,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ReadTextScreen extends StatelessWidget {
  const ReadTextScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimpleScreen(title: "Read Text 📖");
  }
}





class SimpleScreen extends StatelessWidget {
  final String title;

  const SimpleScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Center(
        child: Text(
          "$title\nComing Soon",
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}


