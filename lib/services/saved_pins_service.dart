import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/pin_model.dart';

class SavedPinsService {
  static final _auth = FirebaseAuth.instance;
  static final _db   = FirebaseFirestore.instance;

  /// Notifier to broadcast save/unsave changes across widgets.
  static final ValueNotifier<int> changeNotifier = ValueNotifier(0);

  static String? get _uid => _auth.currentUser?.uid;

  /// Returns the Firestore reference for the current user's saved pins.
  static CollectionReference? get _savesRef {
    final uid = _uid;
    if (uid == null) return null;
    return _db.collection('users').doc(uid).collection('saved_pins');
  }

  /// Saves a pin to Firestore.
  static Future<void> savePin(PinModel pin) async {
    final ref = _savesRef;
    if (ref == null) return;
    await ref.doc(_encodeKey(pin.imageUrl)).set({
      'imageUrl': pin.imageUrl,
      'title': pin.title,
      'saves': pin.saves,
      'aspectRatio': pin.aspectRatio,
      'tags': pin.tags,
      'savedAt': FieldValue.serverTimestamp(),
    });
    changeNotifier.value++;
  }

  /// Removes a pin from Firestore.
  static Future<void> removePin(PinModel pin) async {
    final ref = _savesRef;
    if (ref == null) return;
    await ref.doc(_encodeKey(pin.imageUrl)).delete();
    changeNotifier.value++;
  }

  /// Returns all saved pins for the current user.
  static Future<List<PinModel>> getSavedPins() async {
    final ref = _savesRef;
    if (ref == null) return [];
    final snap = await ref.orderBy('savedAt', descending: true).get();
    return snap.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return PinModel(
        imageUrl: data['imageUrl'] ?? '',
        title: data['title'] ?? '',
        saves: data['saves'] ?? '',
        aspectRatio: (data['aspectRatio'] ?? 1.0).toDouble(),
        tags: List<String>.from(data['tags'] ?? []),
      );
    }).where((p) => p.imageUrl.isNotEmpty).toList();
  }

  /// Returns true if the given imageUrl is saved.
  static Future<bool> isSaved(String imageUrl) async {
    final ref = _savesRef;
    if (ref == null) return false;
    final doc = await ref.doc(_encodeKey(imageUrl)).get();
    return doc.exists;
  }

  /// Firestore doc IDs can't contain slashes — encode the URL.
  static String _encodeKey(String url) =>
      Uri.encodeComponent(url).replaceAll('.', '%2E');
}