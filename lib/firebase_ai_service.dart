import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';

import 'ai_service.dart';

/// Calls Gemini through Firebase AI Logic (Gemini Developer API).
/// There is no API key in the app: Firebase handles access.
class FirebaseAiService implements AiService {
  FirebaseAiService({String model = 'gemini-3.8-flash'})
    : _model = FirebaseAI.googleAI().generativeModel(model: model);

  final GenerativeModel _model;

  @override
  Future<String> ask(String prompt) async {
    try {
      final response = await _model
          .generateContent([Content.text(prompt)])
          .timeout(const Duration(seconds: 45));
      final text = response.text?.trim() ?? '';
      if (text.isEmpty) throw AiException('No answer.');
      return text;
    } on TimeoutException {
      throw AiException('The AI took too long. Try again.');
    } on QuotaExceeded {
      throw RateLimitException();
    } on FirebaseAIException catch (e) {
      throw AiException(e.message);
    }
  }
}
