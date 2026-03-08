import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class LikedPinsService {
  static final _auth = FirebaseAuth.instance;
  static final _db   = FirebaseFirestore.instance;

  /// Notifier to broadcast like/unlike changes across widgets.
  static final ValueNotifier<int> changeNotifier = ValueNotifier(0);

  static String? get _uid => _auth.currentUser?.uid;

  /// Returns the Firestore reference for the current user's liked pins.
  static CollectionReference? get _likesRef {
    final uid = _uid;
    if (uid == null) return null;
    return _db.collection('users').doc(uid).collection('liked_pins');
  }

  /// Returns true if the given imageUrl is liked.
  static Future<bool> isLiked(String imageUrl) async {
    final ref = _likesRef;
    if (ref == null) return false;
    final doc = await ref.doc(_encodeKey(imageUrl)).get();
    return doc.exists;
  }

  /// Likes a pin.
  static Future<void> likePin(String imageUrl) async {
    final ref = _likesRef;
    if (ref == null) return;
    await ref.doc(_encodeKey(imageUrl)).set({
      'imageUrl': imageUrl,
      'likedAt': FieldValue.serverTimestamp(),
    });
    changeNotifier.value++;
  }

  /// Unlikes a pin.
  static Future<void> unlikePin(String imageUrl) async {
    final ref = _likesRef;
    if (ref == null) return;
    await ref.doc(_encodeKey(imageUrl)).delete();
    changeNotifier.value++;
  }

  /// Toggles like state and returns the new state (true = liked).
  static Future<bool> toggle(String imageUrl) async {
    final currently = await isLiked(imageUrl);
    if (currently) {
      await unlikePin(imageUrl);
    } else {
      await likePin(imageUrl);
    }
    return !currently;
  }

  /// Firestore doc IDs can't contain slashes — encode the URL.
  static String _encodeKey(String url) =>
      Uri.encodeComponent(url).replaceAll('.', '%2E');
}