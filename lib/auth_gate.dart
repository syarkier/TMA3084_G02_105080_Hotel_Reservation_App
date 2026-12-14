import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'booking_form_page.dart';
import 'login_page.dart';

/// Shows the login screen when nobody is signed in,
/// and the booking form when a user is signed in.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.auth});

  final FirebaseAuth auth;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: auth.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = snapshot.data;
        if (user == null) return LoginPage(auth: auth);
        return BookingFormPage(userEmail: user.email, onSignOut: auth.signOut);
      },
    );
  }
}
