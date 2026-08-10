class AppLanguage {
  static String currentLanguage = "en-US";

  static String getText(String key) {
    Map<String, Map<String, String>> translations = {
      "en-US": {
        "welcome": "Welcome to Drishti AI",
        "subtitle": "Your AI Assistant for Visually Impaired",
        "voice": "Voice",
        "camera": "Camera OCR",
        "vision": "Vision Assist",
        "navigation": "Navigation",
        "emergency": "Emergency SOS",
        "aichat": "AI Chat",
        "currency": "Currency",
        "torch": "Torch",
      },

      "hi-IN": {
        "welcome": "दृष्टि AI में आपका स्वागत है",
        "subtitle": "दृष्टिबाधित लोगों के लिए आपका AI सहायक",
        "voice": "आवाज़",
        "camera": "कैमरा OCR",
        "vision": "दृष्टि सहायक",
        "navigation": "नेविगेशन",
        "emergency": "आपातकालीन SOS",
        "aichat": "AI चैट",
        "currency": "मुद्रा पहचान",
        "torch": "टॉर्च",
      },

      "mr-IN": {
        "welcome": "दृष्टी AI मध्ये आपले स्वागत आहे",
        "subtitle": "दृष्टिहीनांसाठी तुमचा AI सहाय्यक",
        "voice": "आवाज",
        "camera": "कॅमेरा OCR",
        "vision": "दृष्टी सहाय्यक",
        "navigation": "नेव्हिगेशन",
        "emergency": "आपत्कालीन SOS",
        "aichat": "AI चॅट",
        "currency": "चलन ओळख",
        "torch": "टॉर्च",
      },
    };

    return translations[currentLanguage]?[key] ?? key;
  }
}