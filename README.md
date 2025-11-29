IntelliMate: AI Automation App

A modern, classic-styled Flutter application designed for creating intelligent automation workflows.

Features

Modern Classic UI: Uses a sophisticated color palette (Charcoal, Gold, Off-white) and Playfair Display typography.

Dashboard: Visualizes active automation rules and saved stats.

AI Lab: A playground to test text classification logic (currently mocked).

Getting Started

Install Flutter: Ensure you have the Flutter SDK installed.

Create Project:

flutter create intellimate_app
cd intellimate_app


Add Files: Replace lib/main.dart and pubspec.yaml with the provided files.

Run:

flutter pub get
flutter run


Integrating Real AI/ML

To move from the Mock ML service to real on-device Machine Learning:

Firebase Setup:

Go to the Firebase Console.

Create a project and add an Android/iOS app.

Download google-services.json (Android) or GoogleService-Info.plist (iOS) and place them in their respective directories.

Dependencies:

Uncomment the firebase_core and google_ml_kit lines in pubspec.yaml.

Implement ML Kit:
In lib/main.dart, replace the MLService class with actual logic:

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
// or entity extraction, smart reply, etc.

class RealMLService {
  Future<String> analyze(String input) async {
    // Example: Entity Extraction or custom TFLite model inference
    // final entityExtractor = EntityExtractor(language: EntityExtractorLanguage.english);
    // ... implementation ...
  }
}


Automation Logic

For actual automation (e.g., sending SMS, changing settings), you will need platform-specific packages:

background_fetch for running tasks when the app is closed.

flutter_local_notifications for triggering alerts.

telephony (Android) for SMS handling.