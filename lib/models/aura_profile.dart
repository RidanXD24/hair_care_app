class AuraProfile {
  final String uid;
  final String displayName;
  final String hairType;
  final String dysonDevice;
  final bool routineWithTreatments;
  final String? scalpGoal;
  final int routineEveryDays;
  final int auraGlowStreak;
  final int totalRoutinesCompleted;
  final int dysonUsageCount;
  final DateTime? lastRoutineAt;

  const AuraProfile({
    required this.uid,
    required this.displayName,
    required this.hairType,
    required this.dysonDevice,
    required this.routineWithTreatments,
    required this.scalpGoal,
    required this.routineEveryDays,
    required this.auraGlowStreak,
    required this.totalRoutinesCompleted,
    required this.dysonUsageCount,
    required this.lastRoutineAt,
  });

  factory AuraProfile.initial(String uid) {
    return AuraProfile(
      uid: uid,
      displayName: '',
      hairType: 'Wavy',
      dysonDevice: 'Airwrap',
      routineWithTreatments: false,
      scalpGoal: null,
      routineEveryDays: 2,
      auraGlowStreak: 0,
      totalRoutinesCompleted: 0,
      dysonUsageCount: 0,
      lastRoutineAt: null,
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'displayName': displayName,
        'hairType': hairType,
        'dysonDevice': dysonDevice,
        'routineWithTreatments': routineWithTreatments,
        'scalpGoal': scalpGoal,
        'routineEveryDays': routineEveryDays,
        'auraGlowStreak': auraGlowStreak,
        'totalRoutinesCompleted': totalRoutinesCompleted,
        'dysonUsageCount': dysonUsageCount,
        'lastRoutineAt': lastRoutineAt?.toIso8601String(),
      };

  factory AuraProfile.fromMap(Map<String, dynamic> map) {
    return AuraProfile(
      uid: (map['uid'] ?? '') as String,
      displayName: (map['displayName'] ?? '') as String,
      hairType: (map['hairType'] ?? 'Wavy') as String,
      dysonDevice: (map['dysonDevice'] ?? 'Airwrap') as String,
      routineWithTreatments: (map['routineWithTreatments'] ?? false) as bool,
      scalpGoal: map['scalpGoal'] as String?,
      routineEveryDays: (map['routineEveryDays'] ?? 2) as int,
      auraGlowStreak: (map['auraGlowStreak'] ?? 0) as int,
      totalRoutinesCompleted: (map['totalRoutinesCompleted'] ?? 0) as int,
      dysonUsageCount: (map['dysonUsageCount'] ?? 0) as int,
      lastRoutineAt: map['lastRoutineAt'] == null
          ? null
          : DateTime.tryParse(map['lastRoutineAt'] as String),
    );
  }
}
