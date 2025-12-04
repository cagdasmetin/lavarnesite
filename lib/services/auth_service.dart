import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Register with email
  Future<AppUser?> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = result.user;
      if (user != null) {
        // Create user document in Firestore
        AppUser appUser = AppUser(
          id: user.uid,
          email: email,
          displayName: displayName,
          photoUrl: null,
          createdAt: DateTime.now(),
        );

        await _firestore.collection('users').doc(user.uid).set(appUser.toFirestore());
        return appUser;
      }
      return null;
    } catch (e) {
      print('Register error: $e');
      rethrow;
    }
  }

  // Sign in with email
  Future<AppUser?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = result.user;
      if (user != null) {
        DocumentSnapshot doc = await _firestore.collection('users').doc(user.uid).get();
        // If user document doesn't exist (e.g. manually created user in Auth), handle gracefully
        if (!doc.exists) {
           // Maybe create it or return a basic user
           return AppUser(
             id: user.uid,
             email: user.email ?? '',
             displayName: user.displayName ?? '',
             createdAt: DateTime.now(),
           );
        }
        return AppUser.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      print('Sign in error: $e');
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Get current user
  Stream<AppUser?> get currentUser {
    return _auth.authStateChanges().asyncMap((User? user) async {
      if (user != null) {
        try {
          DocumentSnapshot doc = await _firestore.collection('users').doc(user.uid).get();
          if (doc.exists) {
            return AppUser.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
          } else {
             // Return basic user if doc missing
             return AppUser(
                id: user.uid,
                email: user.email ?? '',
                displayName: user.displayName ?? '',
                createdAt: DateTime.now(),
             );
          }
        } catch (e) {
          print('Error fetching user data: $e');
          return null;
        }
      }
      return null;
    });
  }
}
