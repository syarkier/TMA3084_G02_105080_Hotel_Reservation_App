import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/ai_text.dart';

void main() {
  test('plain text is not changed', () {
    expect(cleanAiAnswer('Visit the Kuching Waterfront.'),
        'Visit the Kuching Waterfront.');
  });

  test('headings lose their # signs', () {
    expect(cleanAiAnswer('### 1. Main Bazaar'), '1. Main Bazaar');
  });

  test('bold text loses its ** signs', () {
    expect(cleanAiAnswer('Try **Carpenter Street** for food'),
        'Try Carpenter Street for food');
  });

  test('bullets become dots and keep their indent', () {
    expect(
      cleanAiAnswer('* **Why visit:** food\n  * Laksa'),
      '• Why visit: food\n  • Laksa',
    );
  });

  test('divider lines and extra blank lines are removed', () {
    expect(cleanAiAnswer('First\n---\n\n\n\nSecond'), 'First\n\nSecond');
  });
}
