import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LocalAuthService {
  final _auth = FirebaseAuth.instance;
  final _db   = FirebaseFirestore.instance;

  /// Registers a new user and saves profile to Firestore
  Future<void> register(String displayName, String username, String password) async {
    // We use username@visualkel.app as the internal email format
    final email = '${username.toLowerCase().trim()}@visualkel.app';

    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Save profile data to Firestore under the user's UID
    await _db.collection('users').doc(cred.user!.uid).set({
      'displayName': displayName,
      'username': username.toLowerCase().trim(),
      'bio': '',
      'avatarUrl': '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Logs in with username and password
  Future<bool> login(String username, String password) async {
    try {
      final email = '${username.toLowerCase().trim()}@visualkel.app';
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Logs out the current user
  Future<void> logout() async {
    await _auth.signOut();
  }

  /// Checks if a user is currently logged in
  Future<bool> isLoggedIn() async {
    return _auth.currentUser != null;
  }

  /// Retrieves the stored username from Firestore
  Future<String?> getUsername() async {
    final doc = await _getUserDoc();
    return doc?['username'];
  }

  /// Retrieves the stored display name from Firestore
  Future<String?> getDisplayName() async {
    final doc = await _getUserDoc();
    return doc?['displayName'];
  }

  /// Retrieves the stored bio from Firestore
  Future<String?> getBio() async {
    final doc = await _getUserDoc();
    return doc?['bio'];
  }

  /// Retrieves the stored avatar URL from Firestore
  Future<String?> getAvatarUrl() async {
    final doc = await _getUserDoc();
    return doc?['avatarUrl'];
  }

  /// Saves updated profile fields to Firestore
  Future<void> saveProfile({
    required String displayName,
    required String bio,
    required String avatarUrl,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).update({
      'displayName': displayName,
      'bio': bio,
      'avatarUrl': avatarUrl,
    });
  }

  /// Helper — fetches the current user's Firestore document
  Future<Map<String, dynamic>?> _getUserDoc() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    final snap = await _db.collection('users').doc(uid).get();
    return snap.data();
  }
}