/// Turns a Firebase Authentication error code into a message for the user.
String authErrorMessage(String code) {
  switch (code) {
    case 'invalid-email':
      return 'That email address is not valid.';
    case 'email-already-in-use':
      return 'An account already exists for that email.';
    case 'weak-password':
      return 'The password is too weak.';
    case 'invalid-credential':
    case 'user-not-found':
    case 'wrong-password':
      return 'Email or password is incorrect.';
    case 'too-many-requests':
      return 'Too many attempts. Try again later.';
    case 'network-request-failed':
      return 'No internet connection.';
    default:
      return 'Something went wrong. Try again.';
  }
}
