import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/ai_screen.dart';
import 'package:hotel_reservation_app/ai_service.dart';

import 'fake_ai_service.dart';

Future<void> pumpAi(WidgetTester tester, AiService service) async {
  await tester.pumpWidget(MaterialApp(home: AiScreen(service: service)));
}

Future<void> ask(WidgetTester tester, AiService service) async {
  await pumpAi(tester, service);
  await tester.enterText(find.byType(TextField), 'Hi');
  await tester.tap(find.text('Ask'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('empty: a hint is shown before any question', (tester) async {
    await pumpAi(tester, FakeAiService(answer: 'Hello'));

    expect(find.text('Ask a question to begin.'), findsOneWidget);
  });

  testWidgets('success: the answer is shown', (tester) async {
    final service = FakeAiService(answer: 'Hello');
    await ask(tester, service);

    expect(find.text('Hello'), findsOneWidget);
    expect(service.lastPrompt, 'Hi');
  });

  testWidgets('error: the message is shown', (tester) async {
    await ask(tester, FakeAiService(error: AiException('Boom')));

    expect(find.text('Boom'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('timeout: the timeout message is shown', (tester) async {
    await ask(
      tester,
      FakeAiService(error: AiException('The AI took too long. Try again.')),
    );

    expect(find.text('The AI took too long. Try again.'), findsOneWidget);
  });

  testWidgets('an unexpected error shows a general message', (tester) async {
    await ask(tester, FakeAiService(error: StateError('bug')));

    expect(find.text('Something went wrong.'), findsOneWidget);
  });

  testWidgets('an empty question is not sent', (tester) async {
    final service = FakeAiService(answer: 'Hello');
    await pumpAi(tester, service);
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();

    expect(find.text('Type a question first.'), findsOneWidget);
    expect(service.calls, 0);
  });

  testWidgets('loading: progress is shown and the button is locked',
      (tester) async {
    final service = SlowAiService();
    await pumpAi(tester, service);
    await tester.enterText(find.byType(TextField), 'Hi');
    await tester.tap(find.text('Ask'));
    await tester.pump();

    expect(find.text('Thinking...'), findsOneWidget);
    expect(find.text('Asking...'), findsOneWidget);
    final button = tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text('Asking...'),
        matching: find.bySubtype<ButtonStyleButton>(),
      ),
    );
    expect(button.onPressed, isNull);

    service.completer.complete('Done');
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsOneWidget);
  });

  testWidgets('Try again sends the question again', (tester) async {
    final service = FakeAiService(error: AiException('Boom'));
    await ask(tester, service);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(service.calls, 2);
  });
}
