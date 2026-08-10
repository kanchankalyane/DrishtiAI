import 'dart:async';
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

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      welcomeVoice();
    });
  }

  Future<void> welcomeVoice() async {
    await flutterTts.setLanguage(AppLanguage.currentLanguage);
    await flutterTts.setSpeechRate(0.45);

    String text;

    if (AppLanguage.currentLanguage == "hi-IN") {
      text = "दृष्टि ए आई में आपका स्वागत है";
    } else if (AppLanguage.currentLanguage == "mr-IN") {
      text = "दृष्टी ए आय मध्ये आपले स्वागत आहे";
    } else {
      text = "Welcome to Drishti AI";
    }

    await flutterTts.speak(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 60,
        elevation: 0,
        centerTitle: true,
        title: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "👁️ Drishti AI",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 26,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 2),
            Text(
              "Helping Vision Beyond Sight",
              style: TextStyle(
                fontSize: 12,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF3949AB),
                Color(0xFF5C6BC0),
              ],
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          children: [

            const SizedBox(height: 4),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.indigo.shade100,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.indigo.withOpacity(0.25),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.visibility,
                size: 60,
                color: Colors.indigo,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              AppLanguage.getText("welcome"),
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              AppLanguage.getText("subtitle"),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black54,
                height: 1.3,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: Colors.indigo.shade50,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: Colors.indigo.shade200,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.language,
                    color: Colors.indigo,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    AppLanguage.currentLanguage == "hi-IN"
                        ? "हिन्दी"
                        : AppLanguage.currentLanguage == "mr-IN"
                        ? "मराठी"
                        : "English",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Colors.indigo,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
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
    );
  }

  Widget featureCard(BuildContext context,
      IconData icon,
      String title,
      Widget screen,) {
    return Card(
      elevation: 12,
      shadowColor: Colors.indigo.withOpacity(0.25),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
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
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFE8EAF6),
                      Color(0xFFC5CAE9),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: Colors.indigo,
                  size: 42,
                ),
              ),

              const SizedBox(height: 18),

              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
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


