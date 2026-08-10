import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class CurrencyAIService {
  static const String apiKey =
      "AQ.Ab8RN6I6yVu5ZONUVP5QcbAeaYv1FIdcuux9mZiULf_eCGMZcQ";

  Future<String> detectCurrency(File image) async {
    final bytes = await image.readAsBytes();
    final base64Image = base64Encode(bytes);

    final url = Uri.parse(
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$apiKey",
    );

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "contents": [
          {
            "parts": [
              {
                "text":
                "You are an Indian currency recognition AI. "
                    "Identify ONLY the denomination of the Indian currency note. "
                    "Reply with ONLY one of these values: "
                    "10,20,50,100,200,500,2000. "
                    "If unclear reply ONLY UNKNOWN."
              },
              {
                "inline_data": {
                  "mime_type": "image/jpeg",
                  "data": base64Image
                }
              }
            ]
          }
        ]
      }),
    );

    print("Status Code: ${response.statusCode}");
    print("Response: ${response.body}");

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);

      return json["candidates"][0]["content"]["parts"][0]["text"]
          .toString()
          .trim();
    }

    return "UNKNOWN";
  }
}