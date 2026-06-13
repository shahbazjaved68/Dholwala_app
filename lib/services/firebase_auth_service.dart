import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// ────────────────────────────────────────────────────────────────
// Central service → all Firebase Auth + Firestore operations
// ────────────────────────────────────────────────────────────────
class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Current logged-in user (nullable)
  User? get currentUser => _auth.currentUser;

  // Stream for auth state changes (use in splash / wrapper later)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ─── SIGN UP ────────────────────────────────────────────────────────────
  Future<bool> signUpWithEmailAndPassword({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    required BuildContext context,
  }) async {
    try {
      // 1. Create auth user
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final user = credential.user;
      if (user == null) return false;

      // 2. Update display name
      await user.updateDisplayName(fullName.trim());

      // 3. Save extra data to Firestore → collection: users / document: uid
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'fullName': fullName.trim(),
        'email': email.trim(),
        'phoneNumber': phoneNumber.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'lastLoginAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // 4. Optional: send verification email
      if (!user.emailVerified) {
        await user.sendEmailVerification();
      }

      return true;
    } on FirebaseAuthException catch (e) {
      String msg = 'Signup failed';
      switch (e.code) {
        case 'weak-password':
          msg = 'Password should be at least 6 characters';
          break;
        case 'email-already-in-use':
          msg = 'Email is already registered';
          break;
        case 'invalid-email':
          msg = 'Invalid email format';
          break;
        default:
          msg = e.message ?? 'An error occurred';
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: Colors.red),
        );
      }
      return false;
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
      return false;
    }
  }

  // ─── LOGIN ──────────────────────────────────────────────────────────────
  Future<bool> loginWithEmailAndPassword({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final user = credential.user;
      if (user != null) {
        // Update last login time
        await _firestore.collection('users').doc(user.uid).update({
          'lastLoginAt': FieldValue.serverTimestamp(),
        });
      }

      return true;
    } on FirebaseAuthException catch (e) {
      String msg = 'Login failed';
      switch (e.code) {
        case 'user-not-found':
          msg = 'No account found with this email';
          break;
        case 'wrong-password':
          msg = 'Incorrect password';
          break;
        case 'user-disabled':
          msg = 'Account has been disabled';
          break;
        default:
          msg = e.message ?? 'An error occurred';
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: Colors.red),
        );
      }
      return false;
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
      return false;
    }
  }

  // ─── PASSWORD RESET ─────────────────────────────────────────────────────
  Future<bool> sendPasswordResetEmail({
    required String email,
    required BuildContext context,
  }) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password reset link sent! Check your inbox.'),
            backgroundColor: Colors.green,
          ),
        );
      }
      return true;
    } on FirebaseAuthException catch (e) {
      String msg = 'Failed to send reset email';
      switch (e.code) {
        case 'user-not-found':
          msg = 'No account found with this email';
          break;
        case 'invalid-email':
          msg = 'Invalid email format';
          break;
        default:
          msg = e.message ?? 'An error occurred';
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: Colors.red),
        );
      }
      return false;
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
      return false;
    }
  }

  // ─── SIGN OUT ───────────────────────────────────────────────────────────
  Future<void> signOut() async {
    await _auth.signOut();
  }
  // ────────────────────────────────────────────────────────────────
// Get user full name from Firestore (or fallback to displayName)
// ────────────────────────────────────────────────────────────────
Future<String> getUserFullName() async {
  final user = currentUser;
  if (user == null) return "Guest";

  // First try Firestore (more reliable for custom fields)
  try {
    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (doc.exists) {
      final data = doc.data();
      final name = data?['fullName'] as String?;
      if (name != null && name.trim().isNotEmpty) return name.trim();
    }
  } catch (e) {
    // silent fail → fallback
  }

  // Fallback to Firebase Auth displayName
  return user.displayName?.trim() ?? "User";
}
}