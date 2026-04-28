import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CabinetService {
  CabinetService._();
  static final CabinetService instance = CabinetService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String _requireUid() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('No authenticated Firebase user found.');
    }
    return uid;
  }

  Future<Map<String, List<String>>> getCabinet() async {
    final uid = _requireUid();
    final doc = await _firestore.collection('users').doc(uid).collection('meta').doc('cabinet').get();
    if (!doc.exists) {
      return {'owned': <String>[], 'fav': <String>[], 'expiry_keys': <String>[]};
    }
    final data = doc.data() ?? <String, dynamic>{};
    final expiries = Map<String, dynamic>.from(data['expiry_dates'] ?? <String, dynamic>{});
    return {
      'owned': List<String>.from(data['owned'] ?? <String>[]),
      'fav': List<String>.from(data['fav'] ?? <String>[]),
      'expiry_keys': expiries.keys.toList(),
    };
  }

  Future<Map<String, DateTime>> getExpiryDates() async {
    final uid = _requireUid();
    final doc = await _firestore.collection('users').doc(uid).collection('meta').doc('cabinet').get();
    if (!doc.exists) return {};
    final data = doc.data() ?? <String, dynamic>{};
    final raw = Map<String, dynamic>.from(data['expiry_dates'] ?? <String, dynamic>{});
    final Map<String, DateTime> parsed = {};
    raw.forEach((key, value) {
      if (value is String) {
        final date = DateTime.tryParse(value);
        if (date != null) parsed[key] = date;
      }
    });
    return parsed;
  }

  Future<void> saveCabinet(
    List<String> ownedIds,
    List<String> favIds, {
    Map<String, DateTime>? expiryDates,
  }) async {
    final uid = _requireUid();
    final expiryPayload = <String, String>{};
    (expiryDates ?? {}).forEach((key, value) {
      expiryPayload[key] = value.toIso8601String();
    });
    await _firestore.collection('users').doc(uid).collection('meta').doc('cabinet').set({
      'owned': ownedIds,
      'fav': favIds,
      'expiry_dates': expiryPayload,
      'updated_at': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
