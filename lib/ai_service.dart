/// One contract for every AI service: send a prompt, get text back.
/// The screen depends on this only. The app gives it the real service,
/// and the tests give it a fake one, so CI needs no key and no internet.
abstract class AiService {
  Future<String> ask(String prompt);
}

/// A failure with a message the screen can show to the user.
class AiException implements Exception {
  AiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The special case for too many requests.
class RateLimitException extends AiException {
  RateLimitException() : super('Too many requests. Wait and try again.');
}
