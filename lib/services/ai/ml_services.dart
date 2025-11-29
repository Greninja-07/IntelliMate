import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:google_mlkit_smart_reply/google_mlkit_smart_reply.dart';

class MLService {
  // Singleton pattern
  static final MLService _instance = MLService._internal();
  factory MLService() => _instance;
  MLService._internal();

  final TextRecognizer _textRecognizer = TextRecognizer();
  final SmartReply _smartReply = SmartReply();

  /// 1. Optical Character Recognition (OCR)
  /// Returns raw text from an input image (InputImage from ML Kit)
  Future<String> extractText(InputImage inputImage) async {
    try {
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
      return recognizedText.text;
    } catch (e) {
      return "Error recognizing text: $e";
    }
  }

  /// 2. Smart Reply Suggestions
  /// Generates quick responses based on chat history
  Future<List<String>> generateSmartReplies(String incomingMessage) async {
    try {
      _smartReply.addMessageToConversationFromRemoteUser(
          incomingMessage, DateTime.now().millisecondsSinceEpoch, "User");
      
      final response = await _smartReply.suggestReplies();
      return response.suggestions;
    } catch (e) {
      return ["Ok", "Received", "Thanks"]; // Fallbacks
    }
  }

  /// Dispose resources to prevent memory leaks
  void dispose() {
    _textRecognizer.close();
    _smartReply.close();
  }
}
