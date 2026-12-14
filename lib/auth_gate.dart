import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'ai_screen.dart';
import 'ai_service.dart';
import 'booking_form_page.dart';
import 'hotel_map_page.dart';
import 'hotel_repository.dart';
import 'login_page.dart';
import 'reservation_repository.dart';

/// Shows the login screen when nobody is signed in,
/// and the booking form when a user is signed in.
class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    required this.auth,
    required this.firestore,
    required this.aiService,
  });

  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final AiService aiService;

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
        return BookingFormPage(
          userEmail: user.email,
          onSignOut: auth.signOut,
          onReserve: (reservation) => ReservationRepository(firestore).add(
            reservation,
            userId: user.uid,
            email: user.email,
          ),
          extraActions: [
            IconButton(
              tooltip: 'Ask AI',
              icon: const Icon(Icons.auto_awesome),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => AiScreen(service: aiService),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Hotel map',
              icon: const Icon(Icons.map),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => HotelMapPage(
                    hotels: HotelRepository(firestore).watchHotels(),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
