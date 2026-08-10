import 'package:flutter/material.dart';
import 'voice_screen.dart';
import 'camera_screen.dart';
import 'vision_assist_screen.dart';
import 'emergency_screen.dart';
import 'navigation_screen.dart';
import '../utils/app_language.dart';
import '../services/voice_command_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Drishti AI"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
          children: [
            _card(
              context,
              Icons.mic,
              AppLanguage.getText("voice"),
              const VoiceAssistantScreen(),
            ),

            _card(
              context,
              Icons.camera_alt,
              AppLanguage.getText("camera"),
              const CameraScreen(),
            ),

            _card(
              context,
              Icons.visibility,
              AppLanguage.getText("vision"),
              const VisionAssistScreen(),
            ),

            _card(
              context,
              Icons.navigation,
              AppLanguage.getText("navigation"),
              const NavigationScreen(),
            ),

            _card(
              context,
              Icons.emergency,
              AppLanguage.getText("emergency"),
              const EmergencyScreen(),
            ),

        ],
        ),
      ),
    );
  }

  Widget _card(
      BuildContext context,
      IconData icon,
      String title,
      Widget screen,
      ) {
    return Card(
      elevation: 5,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => screen),
          );
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 60),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}