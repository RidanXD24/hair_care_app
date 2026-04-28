import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hair_care_app/models/aura_profile.dart';
import 'package:hair_care_app/models/owned_product.dart';
import 'package:hair_care_app/services/notification_service.dart';

class FirestoreService {
  FirestoreService._();
  static final FirestoreService instance = FirestoreService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _profileDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _productsCol(String uid) =>
      _profileDoc(uid).collection('owned_products');

  Stream<AuraProfile?> watchProfile(String uid) {
    return _profileDoc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return AuraProfile.fromMap(doc.data()!);
    });
  }

  Future<AuraProfile> getOrCreateProfile(String uid) async {
    final doc = await _profileDoc(uid).get();
    if (doc.exists) {
      return AuraProfile.fromMap(doc.data()!);
    }
    final initial = AuraProfile.initial(uid);
    await _profileDoc(uid).set(initial.toMap());
    return initial;
  }

  Future<void> saveProfile(AuraProfile profile) async {
    await _profileDoc(profile.uid).set(profile.toMap(), SetOptions(merge: true));
  }

  Stream<List<OwnedProduct>> watchOwnedProducts(String uid) {
    return _productsCol(uid).snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => OwnedProduct.fromMap(doc.data()))
              .toList(),
        );
  }

  Future<void> upsertOwnedProduct({
    required String uid,
    required String productId,
    required bool isFavorite,
    DateTime? expiryDate,
  }) async {
    final docId = productId;
    final payload = OwnedProduct(
      id: docId,
      productId: productId,
      isFavorite: isFavorite,
      expiryDate: expiryDate,
    );

    await _productsCol(uid).doc(docId).set(payload.toMap(), SetOptions(merge: true));

    if (expiryDate != null) {
      await NotificationService.instance.scheduleProductExpiryReminder(
        id: productId.hashCode.abs(),
        productName: productId,
        expiryDate: expiryDate,
      );
    }
  }

  Future<void> recordRoutineCompletion(AuraProfile profile) async {
    final now = DateTime.now();
    final prev = profile.lastRoutineAt;
    final dueGap = Duration(days: profile.routineEveryDays);

    int nextStreak = 1;
    if (prev != null) {
      final diff = now.difference(prev);
      nextStreak = diff <= dueGap + const Duration(days: 1)
          ? profile.auraGlowStreak + 1
          : 1;
    }

    final updated = AuraProfile(
      uid: profile.uid,
      displayName: profile.displayName,
      hairType: profile.hairType,
      dysonDevice: profile.dysonDevice,
      routineWithTreatments: profile.routineWithTreatments,
      scalpGoal: profile.scalpGoal,
      routineEveryDays: profile.routineEveryDays,
      auraGlowStreak: nextStreak,
      totalRoutinesCompleted: profile.totalRoutinesCompleted + 1,
      dysonUsageCount: profile.dysonUsageCount + 1,
      lastRoutineAt: now,
    );

    await saveProfile(updated);

    if (updated.dysonUsageCount % 8 == 0) {
      await NotificationService.instance.scheduleDysonMaintenanceReminder(
        id: 900000 + updated.dysonUsageCount,
        dysonDevice: updated.dysonDevice,
      );
    }
  }
}
