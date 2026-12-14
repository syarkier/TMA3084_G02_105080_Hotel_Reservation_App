import 'dart:async';

import 'package:hotel_reservation_app/ai_service.dart';

/// A fake AI service for tests: no key, no internet.
class FakeAiService implements AiService {
  FakeAiService({this.answer = '', this.error});

  final String answer;
  final Object? error;
  int calls = 0;
  String? lastPrompt;

  @override
  Future<String> ask(String prompt) async {
    calls++;
    lastPrompt = prompt;
    if (error != null) throw error!;
    return answer;
  }
}

/// A fake that waits until the test completes it, to check the loading state.
class SlowAiService implements AiService {
  final completer = Completer<String>();

  @override
  Future<String> ask(String prompt) => completer.future;
}
