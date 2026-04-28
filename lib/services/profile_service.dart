import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileService {
  ProfileService._();
  static final ProfileService instance = ProfileService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String _requireUid() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('No authenticated Firebase user found.');
    }
    return uid;
  }

  Future<Map<String, dynamic>?> getProfile() async {
    final uid = _requireUid();
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    final data = doc.data() ?? <String, dynamic>{};
    return {
      'name': data['name'] ?? '',
      'hair_type': data['hair_type'] ?? 'Wavy',
      'dyson_device': data['dyson_device'] ?? 'Airwrap',
      'ritual_depth': data['ritual_depth'] ?? 'Ultimate',
      'scalp_goal': data['scalp_goal'],
      'notification_prompted': data['notification_prompted'] ?? false,
      'airwrap_health': ((data['airwrap_health'] ?? 1.0) as num).toDouble(),
      'airstrait_health': ((data['airstrait_health'] ?? 1.0) as num).toDouble(),
      'streak_days': (data['streak_days'] ?? 0) as int,
      'last_ritual_at': _parseDate(data['last_ritual_at']),
    };
  }

  DateTime? _parseDate(Object? v) {
    if (v == null) return null;
    if (v is String) return DateTime.tryParse(v);
    if (v is DateTime) return v;
    if (v is Timestamp) return v.toDate();
    return null;
  }

  Future<void> saveProfile(Map<String, dynamic> profile) async {
    final uid = _requireUid();
    final data = {
      'name': profile['name'],
      'hair_type': profile['hair_type'],
      'dyson_device': profile['dyson_device'],
      'ritual_depth': profile['ritual_depth'],
      'scalp_goal': profile['scalp_goal'],
      'notification_prompted': profile['notification_prompted'] ?? false,
      'airwrap_health': profile['airwrap_health'],
      'airstrait_health': profile['airstrait_health'],
      'streak_days': profile['streak_days'],
    };
    if (profile['wipe_last_ritual'] == true) {
      data['last_ritual_at'] = FieldValue.delete();
    } else {
      final last = profile['last_ritual_at'];
      if (last is DateTime) {
        data['last_ritual_at'] = last.toIso8601String();
      } else if (last is String) {
        data['last_ritual_at'] = last;
      }
    }
    await _firestore.collection('users').doc(uid).set(data, SetOptions(merge: true));
  }
}
