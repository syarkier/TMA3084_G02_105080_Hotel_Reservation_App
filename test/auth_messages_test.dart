import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/auth_messages.dart';

void main() {
  test('wrong email or password gives one friendly message', () {
    expect(
      authErrorMessage('invalid-credential'),
      'Email or password is incorrect.',
    );
    expect(
      authErrorMessage('wrong-password'),
      'Email or password is incorrect.',
    );
    expect(
      authErrorMessage('user-not-found'),
      'Email or password is incorrect.',
    );
  });

  test('sign-up errors have their own messages', () {
    expect(
      authErrorMessage('email-already-in-use'),
      'An account already exists for that email.',
    );
    expect(authErrorMessage('weak-password'), 'The password is too weak.');
    expect(
      authErrorMessage('invalid-email'),
      'That email address is not valid.',
    );
  });

  test('an unknown code gives a general message', () {
    expect(
      authErrorMessage('something-new'),
      'Something went wrong. Try again.',
    );
  });
}
