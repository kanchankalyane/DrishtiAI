import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:geolocator/geolocator.dart';
import 'package:vibration/vibration.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:ui';

class NavigationScreen extends StatefulWidget {
  const NavigationScreen({super.key});

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  final TextEditingController _destinationController =
  TextEditingController();

  final FlutterTts _tts = FlutterTts();
  late stt.SpeechToText _speech;

  String _travelMode = "walking";

  String _currentLocation = "Fetching location...";

  bool _isListening = false;
  String _statusMessage = "🎤 Ready";

  @override
  void initState() {
    super.initState();

    _speech = stt.SpeechToText();

    Future.delayed(const Duration(milliseconds: 500), () async {
      await _speak(
        "Navigation ready. Say your destination or type it below.",
      );
    });
  }
  Future<void> _startListening() async {
    bool available = await _speech.initialize();

    if (!available) return;

    setState(() {
      _isListening = true;
      _statusMessage = "🎤 Listening...";
    });

    await _speech.listen(
      onResult: (result) async {
        setState(() {
          _destinationController.text =
              result.recognizedWords;
          _statusMessage = "✅ Destination detected";
        });

        if (result.finalResult) {
          await _speech.stop();

          setState(() {
            _isListening = false;
            _statusMessage = "✅ Destination detected";
          });
        }
      },
    );
  }
  Future<void> _speak(String text) async {
    await _tts.stop();
    await _tts.setSpeechRate(0.5);
    await _tts.setPitch(1.0);
    await _tts.speak(text);
  }
  Future<Position> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw Exception("Location services are disabled.");
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw Exception("Location permission denied.");
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  Future<void> _startNavigation() async {
    final destination = _destinationController.text.trim();

    debugPrint("START NAVIGATION BUTTON PRESSED");
    debugPrint("Destination: $destination");

    if (destination.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter a destination."),
        ),
      );
      return;
    }


    final Position position = await _getCurrentLocation();
    await FirebaseFirestore.instance
        .collection("navigation_history")
        .add({
      "destination": destination,
      "travelMode": _travelMode,
      "currentLocation":
      "${position.latitude}, ${position.longitude}",
      "timestamp": FieldValue.serverTimestamp(),
    });

    setState(() {
      _currentLocation =
      "${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}";

      _statusMessage = "📍 Location found";
    });

    final String origin =
        "${position.latitude},${position.longitude}";

    final Uri mapsUri = Uri.parse(
      "https://www.google.com/maps/dir/?api=1"
          "&origin=$origin"
          "&destination=${Uri.encodeComponent(destination)}"
          "&travelmode=$_travelMode",
    );

    setState(() {
      _statusMessage = "🧭 Starting navigation...";
    });

    await _speak(
      "Starting navigation to ${_destinationController.text}.",
    );

    await Vibration.vibrate(duration: 300);

    await Future.delayed(const Duration(seconds: 2));

    try {
      setState(() {
        _statusMessage = "🗺 Opening Google Maps...";
      });
      await launchUrl(
        mapsUri,
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Unable to open Google Maps."),
        ),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Navigation"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(
              Icons.navigation,
              size: 90,
              color: Colors.blue,
            ),

            const SizedBox(height: 20),

            TextField(

              controller: _destinationController,
              decoration: InputDecoration(
                labelText: "Enter Destination",
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.place),

                suffixIcon: IconButton(
                  icon: Icon(
                    _isListening ? Icons.mic : Icons.mic_none,
                    color: _isListening ? Colors.red : Colors.grey,
                    size: 30,
                  ),
                  onPressed: _startListening,
                ),
              ),
            ),
            const SizedBox(height: 30),

            Row(
              children: [
                const Text(
                  "Travel Mode:",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 20),

                Expanded(
                  child: DropdownButton<String>(
                    value: _travelMode,
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(
                        value: "walking",
                        child: Text("🚶 Walking"),
                      ),
                      DropdownMenuItem(
                        value: "driving",
                        child: Text("🚗 Driving"),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _travelMode = value!;
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: const Icon(
                  Icons.my_location,
                  color: Colors.blue,
                ),
                title: const Text("Current Location"),
                subtitle: Text(_currentLocation),
              ),
            ),
            const SizedBox(height: 15),

            Text(
              _statusMessage,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.blue,
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: _startNavigation,
                icon: const Icon(Icons.navigation),
                label: const Text(
                  "START NAVIGATION",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}