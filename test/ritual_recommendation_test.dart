import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hair_care_app/product_database.dart';
import 'package:hair_care_app/ritual_recommendation.dart';

void main() {
  group('applyConsistencyStreak', () {
    test('first completion starts at 1', () {
      final t = DateTime(2026, 4, 10, 18, 0);
      final u = applyConsistencyStreak(
        now: t,
        lastRitualAt: null,
        currentStreak: 0,
      );
      expect(u.newStreak, 1);
    });

    test('second completion same calendar day does not increase', () {
      final t = DateTime(2026, 4, 10, 20, 0);
      final u = applyConsistencyStreak(
        now: t,
        lastRitualAt: DateTime(2026, 4, 10, 8, 0),
        currentStreak: 1,
      );
      expect(u.newStreak, 1);
    });

    test('next day within window increments', () {
      final u = applyConsistencyStreak(
        now: DateTime(2026, 4, 11, 9, 0),
        lastRitualAt: DateTime(2026, 4, 10, 8, 0),
        currentStreak: 1,
      );
      expect(u.newStreak, 2);
    });

    test('gap over 4 days restarts the chain at 1', () {
      final u = applyConsistencyStreak(
        now: DateTime(2026, 4, 20, 9, 0),
        lastRitualAt: DateTime(2026, 4, 10, 8, 0),
        currentStreak: 9,
      );
      expect(u.newStreak, 1);
    });
  });

  group('pickByHierarchy', () {
    test('favorites outrank owned', () {
      final p1 = AuraHairProducts.curatedProducts
          .firstWhere((e) => e.id == 'oil_all_001');
      final p2 = AuraHairProducts.curatedProducts
          .firstWhere((e) => e.id == 'oil_all_003');
      final pick = pickByHierarchy(
        [p1, p2],
        ownedIds: {'oil_all_003'},
        favIds: {'oil_all_001'},
        random: Random(0),
      );
      expect(pick?.id, 'oil_all_001');
    });
  });

  group('Lush / straight gating', () {
    test('dandruff goal allows heavy treatment on straight', () {
      expect(allowsLushStyleTreatmentForStraight('Treat Dandruff/Dryness'), true);
    });
    test('null goal disallows for straight', () {
      expect(allowsLushStyleTreatmentForStraight(null), false);
    });
  });
}
