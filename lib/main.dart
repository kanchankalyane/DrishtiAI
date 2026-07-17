import 'dart:async';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'screens/home_screen.dart';
import 'screens/camera_screen.dart';
import 'screens/voice_screen.dart';
import 'screens/language_screen.dart';
import 'screens/vision_assist_screen.dart';

void main() {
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
      backgroundColor: Colors.indigo,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(
              Icons.visibility,
              color: Colors.white,
              size: 120,
            ),
            SizedBox(height: 30),
            Text(
              "DrishtiAI",
              style: TextStyle(
                color: Colors.white,
                fontSize: 42,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 15),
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

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("DrishtiAI"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 20),

            const Icon(
              Icons.visibility,
              size: 100,
              color: Colors.indigo,
            ),

            const SizedBox(height: 20),

            const Text(
              "Welcome to DrishtiAI",
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              "Your AI Assistant for Visually Impaired",
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 40),

            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                children: [

                  featureCard(
                    context,
                    Icons.mic,
                    "Voice",
                    VoiceAssistantScreen(),
                  ),

                  featureCard(
                    context,
                    Icons.camera_alt,
                    "Camera",
                     CameraScreen(),
                  ),

                  featureCard(
                    context,
                    Icons.remove_red_eye,
                    "Vision Assist",
                    const VisionAssistScreen(),
                  ),

                  featureCard(
                    context,
                    Icons.smart_toy,
                    "AI Chat",
                    const AIChatScreen(),
                  ),

                  featureCard(
                    context,
                    Icons.currency_rupee,
                    "Currency",
                    const CurrencyScreen(),
                  ),

                  featureCard(
                    context,
                    Icons.sos,
                    "Emergency",
                    const EmergencyScreen(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget featureCard(
      BuildContext context,
      IconData icon,
      String title,
      Widget screen,
      ) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => screen),
          );
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 55,
              color: Colors.indigo,
            ),
            const SizedBox(height: 15),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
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

class AIChatScreen extends StatelessWidget {
  const AIChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimpleScreen(title: "AI Chat 🤖");
  }
}

class CurrencyScreen extends StatelessWidget {
  const CurrencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimpleScreen(title: "Currency 💵");
  }
}

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimpleScreen(title: "Emergency 🚨");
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