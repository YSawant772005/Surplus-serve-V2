// lib/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../models/user_profile.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Set by the demo login button. No Firebase account is required.
  static UserProfile? demoProfile;
  static bool get isDemo => demoProfile != null;

  static void startDemo() {
    demoProfile = UserProfile(
      id: 'demo-user',
      name: 'Demo User',
      email: 'demo@surplusserve.app',
      phone: '+10000000000',
      address: 'Demo City',
      role: 'NGO',
      ngoName: 'Demo NGO',
      createdAt: DateTime.now(),
    );
  }

  static String? get webGoogleClientId {
    final value = dotenv.env['GOOGLE_SIGNIN_WEB_CLIENT_ID']?.trim();
    if (value == null || value.isEmpty || value.startsWith('your_')) return null;
    return value;
  }

  GoogleSignIn _googleSignIn() {
    if (kIsWeb && webGoogleClientId != null) {
      return GoogleSignIn(clientId: webGoogleClientId);
    }
    return GoogleSignIn();
  }

  // ---------------- CURRENT USER ----------------
  User? get currentUser => _auth.currentUser;
  String? get currentUserId => demoProfile?.id ?? _auth.currentUser?.uid;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ---------------- EMAIL SIGN UP ----------------
  Future<UserCredential> signUp(String email, String password) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ---------------- EMAIL SIGN IN ----------------
  Future<UserCredential> signIn(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ---------------- GOOGLE SIGN IN ----------------
  Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb && webGoogleClientId == null) {
      throw 'Google sign-in needs a web client ID. Use email/password for this demo.';
    }
    try {
      final GoogleSignInAccount? googleUser =
          await _googleSignIn().signIn();

      if (googleUser == null) {
        throw 'Google sign-in cancelled';
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final AuthCredential credential =
          GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await _auth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw e.toString();
    }
  }

  // ---------------- SIGN OUT ----------------
  Future<void> signOut() async {
    demoProfile = null;
    if (!kIsWeb || webGoogleClientId != null) {
      await _googleSignIn().signOut();
    }
    await _auth.signOut();
  }

  // ---------------- USER PROFILE ----------------
  Future<UserProfile?> getCurrentUserProfile() async {
    final uid = currentUserId;
    if (uid == null) return null;

    if (demoProfile != null) return demoProfile;

    try {
      final doc =
          await _firestore.collection('users').doc(uid).get();

      if (!doc.exists) return null;
      return UserProfile.fromFirestore(doc);
    } catch (_) {
      return null;
    }
  }

  // ---------------- PASSWORD RESET ----------------
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ---------------- ERROR HANDLING ----------------
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'account-exists-with-different-credential':
        return 'Account exists with a different sign-in method.';
      default:
        return e.message ?? 'An authentication error occurred.';
    }
  }
}

Future<void> checkScheduledDeletion(String userId) async {
  try {
    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .get();
        
    if (userDoc.exists) {
      final data = userDoc.data();
      final scheduledForDeletion = data?['scheduledForDeletion'] ?? false;
      
      if (scheduledForDeletion) {
        // User logged in - cancel deletion
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .update({
          'scheduledForDeletion': false,
          'deletionDate': FieldValue.delete(),
        });
      }
    }
  } catch (e) {
    debugPrint('Error checking scheduled deletion: $e');
  }
}