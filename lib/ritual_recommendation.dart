import 'dart:math';

import 'package:hair_care_app/product_database.dart';

/// Project documentation: "Power of One" + consistency streak are implemented here
/// for straightforward **unit tests** (see [test/ritual_recommendation_test.dart]).
const String kLushRootsPreShowerId = 'lush_roots_treatment';

/// Treated as "Volume" goal for Lush/Holiroots eligibility on straight hair.
const String kGoalGrowthVolume = 'Growth & Length Stimulation';

/// Treated as "Scalp Health" for Lush/Holiroots eligibility on straight hair.
const String kGoalScalpHealth = 'Treat Dandruff/Dryness';

class StreakUpdate {
  final int newStreak;
  final DateTime newLastRitualAt;
  const StreakUpdate(this.newStreak, this.newLastRitualAt);
}

/// "Consistency" streak: must complete at least once every **4 calendar days** to continue the chain.
/// At most one increment per **calendar day**; finishing again the same day does not add to the count.
StreakUpdate applyConsistencyStreak({
  required DateTime now,
  required DateTime? lastRitualAt,
  required int currentStreak,
}) {
  if (lastRitualAt == null) {
    return StreakUpdate(1, now);
  }
  final today = DateTime(now.year, now.month, now.day);
  final lastDay = DateTime(
    lastRitualAt.year,
    lastRitualAt.month,
    lastRitualAt.day,
  );
  final gapDays = today.difference(lastDay).inDays;
  if (gapDays == 0) {
    return StreakUpdate(currentStreak, lastRitualAt);
  }
  if (gapDays > 4) {
    return StreakUpdate(1, now);
  }
  return StreakUpdate(currentStreak + 1, now);
}

/// Whether [lush_roots_treatment] (and heavy HoliRoots pre-wash) fit straight hair.
bool allowsLushStyleTreatmentForStraight(String? scalpGoal) {
  if (scalpGoal == kGoalScalpHealth || scalpGoal == kGoalGrowthVolume) {
    return true;
  }
  return false;
}

List<String> _serumIdsForScalpGoal(String? goal) {
  if (goal == kGoalGrowthVolume) {
    return const ['kerastase_genesis_serum', 'serum_scl_002'];
  }
  return const ['kerastase_specifique_night', 'serum_scl_001'];
}

/// Picks [Product]s whose category is Scalp Serum or Hair Oil, matching [hairType], with serum IDs scoped by [scalpGoal] (Ultimate only).
List<Product> buildUltimatePowerOfOnePool({
  required String hairType,
  required String? scalpGoal,
  List<String> extraExcludeIds = const [],
}) {
  final exclude = <String>{...extraExcludeIds};
  final list = <Product>[];
  final serumIds = _serumIdsForScalpGoal(scalpGoal).toSet();
  for (final p in AuraHairProducts.curatedProducts) {
    if (exclude.contains(p.id)) continue;
    final hair =
        p.suitableFor.contains(hairType) || p.suitableFor.contains('All');
    if (!hair) continue;
    if (p.category == 'Scalp Serum' && serumIds.contains(p.id)) {
      list.add(p);
    } else if (p.category == 'Hair Oil') {
      list.add(p);
    }
  }
  if (list.isEmpty) {
    for (final p in AuraHairProducts.curatedProducts) {
      if (p.category == 'Hair Oil' &&
          (p.suitableFor.contains(hairType) || p.suitableFor.contains('All'))) {
        if (!exclude.contains(p.id)) list.add(p);
      }
    }
  }
  return list;
}

/// Favorites (heart) over cabinet ownership over random among [candidates].
Product? pickByHierarchy(
  List<Product> candidates, {
  required Set<String> ownedIds,
  required Set<String> favIds,
  required Random random,
}) {
  if (candidates.isEmpty) return null;
  final favs = candidates.where((p) => favIds.contains(p.id)).toList();
  if (favs.isNotEmpty) {
    return favs[random.nextInt(favs.length)];
  }
  final owned = candidates.where((p) => ownedIds.contains(p.id)).toList();
  if (owned.isNotEmpty) {
    return owned[random.nextInt(owned.length)];
  }
  return candidates[random.nextInt(candidates.length)];
}

/// Single-category / legacy flow (e.g. Shampoo): category substring match, then hierarchy.
Product? findBestInCategory(
  String categoryFragment,
  String hairType, {
  required Set<String> ownedIds,
  required Set<String> favIds,
  required Random random,
  List<String> preferredIds = const [],
  Set<String> excludedIds = const {},
}) {
  final all = AuraHairProducts.curatedProducts;
  var suitable = all.where((p) {
    if (excludedIds.contains(p.id)) return false;
    final cat = p.category.toLowerCase();
    if (!cat.contains(categoryFragment.toLowerCase())) return false;
    return p.suitableFor.contains(hairType) || p.suitableFor.contains('All');
  }).toList();

  if (suitable.isEmpty) return null;
  if (preferredIds.isNotEmpty) {
    final narrowed = suitable.where((p) => preferredIds.contains(p.id)).toList();
    if (narrowed.isNotEmpty) {
      suitable = narrowed;
    }
  }
  return pickByHierarchy(suitable, ownedIds: ownedIds, favIds: favIds, random: random);
}
