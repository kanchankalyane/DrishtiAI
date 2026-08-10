import 'package:flutter/material.dart';
import '../vision/vision_assist_view.dart';

class VisionAssistScreen extends StatelessWidget {
  const VisionAssistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Vision Assist',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SafeArea(
        child: VisionAssistView(),
      ),
    );
  }
}