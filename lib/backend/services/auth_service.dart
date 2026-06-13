// lib/backend/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream to listen to auth state changes
  Stream<User?> get userStream => _auth.authStateChanges();

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Helper method to convert phone number to a valid email format
  String _phoneToEmail(String phone) {
    // Remove spaces and any '+' symbols
    String cleanPhone = phone.replaceAll(' ', '').replaceAll('+', '');
    return '$cleanPhone@beespeed.com';
  }

  // Simulated Phone SignUp (Uses Email/Password)
  Future<UserCredential> signUpWithPhoneAndPassword({
    required String phone,
    required String password,
  }) async {
    String email = _phoneToEmail(phone);
    return await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Simulated Phone SignIn (Uses Email/Password)
  Future<UserCredential> signInWithPhoneAndPassword({
    required String phone,
    required String password,
  }) async {
    String email = _phoneToEmail(phone);
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
