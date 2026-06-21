import 'package:beespeed/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/Provider.dart';
import 'package:beespeed/backend/services/auth_service.dart';
import 'package:beespeed/backend/services/firestore_service.dart';
import 'package:beespeed/backend/services/messaging_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:beespeed/admin/dashboard.dart';
import 'package:beespeed/admin/users_screen.dart';
import 'firebase_options.dart';

// Background handler for FCM messages
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  // We rely on Cloud Function to send 'stop' or 'ring' actions via topic.
  if (message.data['action'] == 'stop') {
    // No-op in background; when driver opens app, firestore listener will stop ringing.
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Ensure default zones exist in Firestore
    try {
      await FirestoreService().ensureZonesExist();
    } catch (e) {
      debugPrint('Failed to ensure zones: $e');
    }

    // Initialize messaging
    try {
      await MessagingService().init();
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    } catch (e) {
      debugPrint('Messaging init failed: $e');
    }

  } catch (e) {
    debugPrint("Firebase initialization error: $e");
  }

  runApp(
    MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<FirestoreService>(create: (_) => FirestoreService()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Photo',
      debugShowCheckedModeBanner: false,
      routes: {
        '/': (ctx) => const SplashScreen(),
        '/admin': (ctx) => const AdminDashboard(),
        '/admin/users': (ctx) => const AdminUsersScreen(),
      },
      initialRoute: '/',
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Image.asset(
          'assets/5949407317562428737 (1).jpg',
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}