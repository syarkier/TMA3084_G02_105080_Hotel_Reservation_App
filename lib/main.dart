import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'ai_service.dart';
import 'auth_gate.dart';
import 'firebase_ai_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // App Check proves requests come from this app. The debug provider is for
  // development only: register its token under App Check, Manage debug tokens.
  if (!kIsWeb) {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: const AndroidDebugProvider(),
      providerApple: const AppleDebugProvider(),
    );
  }
  runApp(
    HotelApp(
      auth: FirebaseAuth.instance,
      firestore: FirebaseFirestore.instance,
      aiService: FirebaseAiService(),
    ),
  );
}

class HotelApp extends StatelessWidget {
  const HotelApp({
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
    final colorScheme = ColorScheme.fromSeed(seedColor: Colors.teal);

    return MaterialApp(
      title: 'Hotel Kenyalang',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colorScheme,
        useMaterial3: true,
        // Change 1: teal theme, coloured centred AppBar, rounded fields
        appBarTheme: AppBarTheme(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          centerTitle: true,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: colorScheme.surfaceContainerHighest,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      home: AuthGate(auth: auth, firestore: firestore, aiService: aiService),
    );
  }
}
