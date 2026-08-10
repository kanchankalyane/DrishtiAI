import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:url_launcher/url_launcher.dart';
import 'package:vibration/vibration.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> {
final TextEditingController _contactController =
TextEditingController();
final TextEditingController _nameController = TextEditingController();

final FlutterTts _tts = FlutterTts();
late stt.SpeechToText _speech;

bool _hasSavedContact = false;
bool _isEditing = false;
bool _isListening = false;
String _statusMessage = "🎤 Tap the microphone";
bool _isCountdownActive = false;
int _countdown = 3;
bool _cancelSOS = false;

@override
void initState() {
  super.initState();

  _speech = stt.SpeechToText();

  _loadContact().then((_) {
    _welcomeMessage();
  });
}


Future<void> _loadContact() async {
final prefs = await SharedPreferences.getInstance();

final contact =
prefs.getString('emergency_contact') ?? '';
final name =
    prefs.getString('emergency_name') ?? '';

setState(() {
_contactController.text = contact;
_nameController.text = name;
_hasSavedContact = contact.isNotEmpty;
_isEditing = false;
});
}

Future<void> _saveContact() async {
final prefs = await SharedPreferences.getInstance();

await prefs.setString(
'emergency_contact',
_contactController.text.trim(),
);
await prefs.setString(
  'emergency_name',
  _nameController.text.trim(),
);

setState(() {
_hasSavedContact = true;
_isEditing = false;
});

await _speak(
"Emergency contact saved successfully.",
);

if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text(
"Emergency contact saved successfully.",
),
),
);
}

Future<void> _speak(String text) async {
await _tts.stop();
await _tts.setSpeechRate(0.5);
await _tts.setPitch(1.0);
await _tts.speak(text);
}
Future<void> _welcomeMessage() async {
  String name = _nameController.text.trim();

  if (name.isEmpty) {
    await _speak(
      "Welcome to Emergency SOS. Press the red SOS button or say Help if you need assistance.",
    );
  } else {
    await _speak(
      "Welcome to Emergency SOS. Your emergency contact is $name. Press the red SOS button or say Help if you need assistance.",
    );
  }
}
Future<void> _vibrate() async {
  bool? hasVibrator = await Vibration.hasVibrator();

  if (hasVibrator == true) {
    Vibration.vibrate(duration: 500);
  }
}
Future<void> _startListening() async {
bool available = await _speech.initialize();

debugPrint("Speech available: $available");


if (!available) {
await _speak(
"Voice recognition is not available.",
);
return;
}


setState(() {
  _isListening = true;
  _statusMessage = "🎤 Listening...";

});

await _speech.listen(
onResult: (result) async {
final words =
result.recognizedWords.toLowerCase();

if (words.contains("help") ||
  words.contains("help me") ||
  words.contains("i need help") ||
  words.contains("emergency") ||
  words.contains("sos") ||
  words.contains("please help") ||
  words.contains("save me") ||
  words.contains("i am in danger") ||
  words.contains("need assistance") ||
  words.contains("call my family")) {

await _speech.stop();

setState(() {
  _isListening = false;
  _statusMessage = "✅ Emergency command detected";
});

await _vibrate();

await _speak(
"Emergency detected.",
);

await _sendSOS();
}
},
);
}
Future<Position> _getCurrentLocation() async {
bool serviceEnabled;
LocationPermission permission;

serviceEnabled =
await Geolocator.isLocationServiceEnabled();

if (!serviceEnabled) {
throw Exception("Location services are disabled.");
}

permission = await Geolocator.checkPermission();

if (permission == LocationPermission.denied) {
permission = await Geolocator.requestPermission();

if (permission == LocationPermission.denied) {
throw Exception("Location permission denied.");
}
}

if (permission == LocationPermission.deniedForever) {
throw Exception(
"Location permission permanently denied.",
);
}

return await Geolocator.getCurrentPosition(
desiredAccuracy: LocationAccuracy.high,
);
}
Future<void> _startSOSCountdown() async {
  setState(() {
    _isCountdownActive = true;
    _cancelSOS = false;
    _countdown = 3;
  });

  for (int i = 3; i >= 1; i--) {
    setState(() {
      _countdown = i;
    });

    await _vibrate();
    await _speak("$i");

    await Future.delayed(const Duration(seconds: 1));
    if (_cancelSOS) {
      setState(() {
        _isCountdownActive = false;
        _statusMessage = "🚫 SOS Cancelled";
      });

      await _speak("Emergency cancelled.");
      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;

      setState(() {
        _statusMessage = "🎤 Tap the microphone";
      });
      return;
    }

  }

  setState(() {
    _isCountdownActive = false;
  });

  await _sendSOS();
}
Future<void> _sendSOS() async {
try {
  await _vibrate();
  setState(() {
    _statusMessage = "📨 Preparing SOS...";
  });
await _speak("Preparing emergency message.");

Position position = await _getCurrentLocation();
  await FirebaseFirestore.instance.collection("sos_history").add({
    "contactName": _nameController.text.trim(),
    "contactNumber": _contactController.text.trim(),
    "latitude": position.latitude,
    "longitude": position.longitude,
    "timestamp": FieldValue.serverTimestamp(),
  });
  setState(() {
    _statusMessage = "📍 Location found";
  });

final number = _contactController.text.trim();

if (number.isEmpty) {
if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text(
"Please save an emergency contact.",
),
),
);
return;
}

final message = '''
🚨 EMERGENCY!

I need immediate help.

My current location:

https://maps.google.com/?q=${position.latitude},${position.longitude}

Sent from DrishtiAI.
''';

final Uri smsUri = Uri(
scheme: "sms",
path: number,
queryParameters: {
"body": message,
},
);

if (await canLaunchUrl(smsUri)) {
await _speak("Opening messages.");
setState(() {
  _statusMessage = "📱 Opening Messages...";
});
await launchUrl(smsUri);
setState(() {
  _statusMessage = "🎤 Tap the microphone";
});
}
} catch (e) {
if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(e.toString()),
),
);
}
}

Future<void> _callEmergency() async {
final number = _contactController.text.trim();

if (number.isEmpty) return;

final Uri phoneUri = Uri(
scheme: "tel",
path: number,
);

if (await canLaunchUrl(phoneUri)) {
await launchUrl(phoneUri);
}
}

Future<void> _sendSOSAndCall() async {
  await _sendSOS();

  // Give the SMS app a moment to open
  await Future.delayed(const Duration(seconds: 2));

  await _callEmergency();
}
@override
void dispose() {
  _contactController.dispose();
  _nameController.dispose();
  _tts.stop();
  _speech.stop();
  super.dispose();
}
@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: const Text("Emergency SOS"),
      centerTitle: true,
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [

          const Icon(
            Icons.emergency,
            size: 90,
            color: Colors.red,
          ),

          const SizedBox(height: 20),

          Text(
            _isCountdownActive
                ? "🚨 Sending SOS in $_countdown..."
                : _statusMessage,
            style: TextStyle(
              fontSize: 18,
              color: _isListening
                  ? Colors.green
                  : Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),
          if (_isCountdownActive) ...[
            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  setState(() {
                    _cancelSOS = true;
                  });
                },
                icon: const Icon(Icons.close),
                label: const Text(
                  "CANCEL SOS",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),
          ],

          FloatingActionButton(
            backgroundColor:
            _isListening
                ? Colors.green
                : Colors.red,
            onPressed: _startListening,
            child: Icon(
              _isListening
                  ? Icons.mic
                  : Icons.mic_none,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 30),

          if (!_hasSavedContact || _isEditing) ...[
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Contact Name",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),

            const SizedBox(height: 15),
            TextField(
              controller: _contactController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "Emergency Contact",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saveContact,
                icon: const Icon(Icons.save),
                label: Text(
                  _hasSavedContact
                      ? "Update Contact"
                      : "Save Contact",
                ),
              ),
            ),

          ] else ...[

            Card(
              elevation: 4,
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.red,
                  child: Icon(
                    Icons.person,
                    color: Colors.white,
                  ),
                ),
                title: Text(
                  _nameController.text.isEmpty
                      ? "Emergency Contact"
                      : _nameController.text,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),

                subtitle: Text(
                  _contactController.text,
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () async {
                    final shouldEdit = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text("Edit Contact"),
                        content: const Text(
                          "Do you want to change the emergency contact?",
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text("Cancel"),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text("Edit"),
                          ),
                        ],
                      ),
                    );

                    if (shouldEdit == true) {
                      setState(() {
                        _isEditing = true;
                      });
                    }
                  },
                ),
              ),
            ),

          ],

          const SizedBox(height: 30),

          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: _isCountdownActive
                  ? null
                  : _startSOSCountdown,
              icon: const Icon(Icons.sos),
              label: const Text(
                "SEND SOS MESSAGE",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 15),

          SizedBox(
            width: double.infinity,
            height: 55,
            child: OutlinedButton.icon(
              onPressed: _callEmergency,
              icon: const Icon(Icons.call),
              label: const Text(
                "CALL EMERGENCY CONTACT",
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