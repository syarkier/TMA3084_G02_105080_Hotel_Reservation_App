import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/ai_service.dart';
import 'package:hotel_reservation_app/with_backoff.dart';

void main() {
  test('returns the answer on the first try', () async {
    var calls = 0;
    final result = await withBackoff(() async {
      calls++;
      return 'ok';
    }, initialDelay: Duration.zero);

    expect(result, 'ok');
    expect(calls, 1);
  });

  test('retries after a rate limit, then succeeds', () async {
    var calls = 0;
    final result = await withBackoff(() async {
      calls++;
      if (calls < 3) throw RateLimitException();
      return 'ok';
    }, initialDelay: Duration.zero);

    expect(result, 'ok');
    expect(calls, 3);
  });

  test('gives up after the last retry', () async {
    var calls = 0;
    await expectLater(
      withBackoff(() async {
        calls++;
        throw RateLimitException();
      }, retries: 2, initialDelay: Duration.zero),
      throwsA(isA<RateLimitException>()),
    );
    expect(calls, 3);
  });
}
