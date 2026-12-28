import '../data/badges.dart';
import 'engagement.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Stocke les statistiques et préférences localement (aucun compte requis).
class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  late SharedPreferences _prefs;

  // Clés
  static const _kTotalBreaks = 'total_breaks';
  static const _kStreak = 'streak';
  static const _kLastActiveDay = 'last_active_day';
  static const _kInactivityMinutes = 'inactivity_minutes';
  static const _kMonitoringEnabled = 'monitoring_enabled';
  static const _kOnboarded = 'onboarded';
  static const _kLanguage = 'language_code'; // null/'' = langue du système
  static const _kDiscreetOnly = 'discreet_only';
  static const _kScheduleEnabled = 'schedule_enabled';
  static const _kStartHour = 'start_hour';
  static const _kStartMinute = 'start_minute';
  static const _kEndHour = 'end_hour';
  static const _kEndMinute = 'end_minute';
  static const _kActiveDays = 'active_days'; // ex: "1,2,3,4,5" (lun-ven)
  static const _kTriedExercises = 'tried_exercises'; // IDs séparés par ','
  static const _kSeenBadges = 'seen_badges'; // IDs séparés par ','
  static const _kStepsToReset = 'steps_to_reset';

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ── Pauses ────────────────────────────────────────────────
  int get totalBreaks => _prefs.getInt(_kTotalBreaks) ?? 0;

  Future<BreakReward> incrementBreaks(
      {int seconds = 0,
      bool active = false,
      bool discreet = false,
      String exerciseId = '',
      DateTime? at}) async {
    final now = at ?? DateTime.now();
    await _prefs.setInt(_kTotalBreaks, totalBreaks + 1);
    final shieldUsed = await _updateStreak(now);
    final history = _history;
    final key = _dayKey(now);
    final day = history[key] ?? <String, dynamic>{};
    day['breaks'] = (day['breaks'] as int? ?? 0) + 1;
    day['seconds'] = (day['seconds'] as int? ?? 0) + seconds;
    day['active'] = (day['active'] as int? ?? 0) + (active ? 1 : 0);
    final previousXp = totalXp;
    int earned = 0;
    bool missionCompleted = false;
    if (seconds >= 60 && exerciseId.isNotEmpty) {
      final qualified = (day['qualified'] as int? ?? 0) + 1;
      day['qualified'] = qualified;
      if (qualified <= 6) earned += 10;
      final ids = Set<String>.from(day['exercises'] as List? ?? [])
        ..add(exerciseId);
      day['exercises'] = ids.toList();
      final periods = Set<String>.from(day['periods'] as List? ?? [])
        ..add(now.hour < 12 ? 'am' : 'pm');
      day['periods'] = periods.toList();
      if (discreet && now.hour < 14) {
        day['discreetBefore14'] = (day['discreetBefore14'] as int? ?? 0) + 1;
      }
      if (DailyMission.forDay(now, day).complete &&
          day['missionAwarded'] != true) {
        earned += 20;
        day['missionAwarded'] = true;
        missionCompleted = true;
      }
      final counts = exerciseCounts;
      counts[exerciseId] = (counts[exerciseId] ?? 0) + 1;
      await _prefs.setString('exercise_counts', jsonEncode(counts));
    }
    day['xp'] = (day['xp'] as int? ?? 0) + earned;
    await _prefs.setInt('growth_xp', previousXp + earned);
    history[key] = day;
    // Keep a bounded local journal; historical totals are preserved separately.
    final cutoff = DateTime(now.year, now.month, now.day - 90);
    history.removeWhere((key, _) {
      final parts = key.split('-').map(int.parse).toList();
      return DateTime(parts[0], parts[1], parts[2]).isBefore(cutoff);
    });
    await _prefs.setString('break_history_v1', jsonEncode(history));
    return BreakReward(
        xp: earned,
        missionCompleted: missionCompleted,
        levelUp: Levels.compute(totalBreaks).level >
            Levels.compute(totalBreaks - 1).level,
        shieldUsed: shieldUsed);
  }

  int get totalXp => _prefs.getInt('growth_xp') ?? 0;
  Map<String, int> get exerciseCounts => Map<String, int>.from(
      jsonDecode(_prefs.getString('exercise_counts') ?? '{}') as Map);
  int badgeProgress(BodyBadge badge) =>
      badge.exercises.fold(0, (sum, id) => sum + (exerciseCounts[id] ?? 0));
  DailyMission missionAt(DateTime now) => DailyMission.forDay(
      now, Map<String, dynamic>.from(_history[_dayKey(now)] ?? {}));
  DailyMission get todayMission => missionAt(DateTime.now());
  int get shields => _prefs.getInt('streak_shields') ?? 1;
  List<String> get protectedDays =>
      _prefs.getStringList('protected_days') ?? [];
  String _weekKey(DateTime now) =>
      _dayKey(DateTime(now.year, now.month, now.day - now.weekday + 1));
  bool canClaimShield(DateTime now) =>
      shields == 0 &&
      activeDaysThisWeek(now) >= 4 &&
      _prefs.getString('shield_claim_week') != _weekKey(now);
  Future<void> claimShield([DateTime? at]) async {
    final now = at ?? DateTime.now();
    if (!canClaimShield(now)) return;
    await _prefs.setString('shield_claim_week', _weekKey(now));
    await _prefs.setInt('streak_shields', 1);
  }

  Map<String, dynamic> get _history => Map<String, dynamic>.from(
      jsonDecode(_prefs.getString('break_history_v1') ?? '{}') as Map);
  int breaksOn(DateTime day) =>
      (_history[_dayKey(day)]?['breaks'] as int?) ?? 0;
  int get todayBreaks => breaksOn(DateTime.now());
  int get todayActiveBreaks =>
      (_history[_dayKey(DateTime.now())]?['active'] as int?) ?? 0;
  int get todaySeconds =>
      (_history[_dayKey(DateTime.now())]?['seconds'] as int?) ?? 0;
  int get dailyGoal => _prefs.getInt('daily_goal') ?? 3;
  Future<void> setDailyGoal(int goal) =>
      _prefs.setInt('daily_goal', goal.clamp(1, 6));
  int activeDaysThisWeek([DateTime? at]) {
    final now = at ?? DateTime.now();
    final monday = DateTime(now.year, now.month, now.day - now.weekday + 1);
    return List.generate(now.weekday,
            (i) => DateTime(monday.year, monday.month, monday.day + i))
        .where((day) => breaksOn(day) > 0)
        .length;
  }

  bool get gardenUnlocked => _prefs.getBool('garden_unlocked') ?? false;
  Future<void> unlockGarden() => _prefs.setBool('garden_unlocked', true);
  bool get gardenSelected => _prefs.getBool('garden_selected') ?? false;
  Future<void> selectGarden(bool value) =>
      _prefs.setBool('garden_selected', value && gardenUnlocked);

  // ── Exercices essayés (pour le badge "Wigglopédiste") ─────
  Set<String> get triedExercises {
    final raw = _prefs.getString(_kTriedExercises) ?? '';
    if (raw.isEmpty) return {};
    return raw.split(',').toSet();
  }

  Future<void> markExerciseTried(String id) async {
    final s = triedExercises..add(id);
    await _prefs.setString(_kTriedExercises, s.join(','));
  }

  // ── Badges déjà affichés (pour ne pas re-popper la pop-up) ──
  Set<String> get seenBadges {
    final raw = _prefs.getString(_kSeenBadges) ?? '';
    if (raw.isEmpty) return {};
    return raw.split(',').toSet();
  }

  Future<void> markBadgeSeen(String id) async {
    final s = seenBadges..add(id);
    await _prefs.setString(_kSeenBadges, s.join(','));
  }

  // ── Série (streak) ────────────────────────────────────────
  int get streak => streakAt(DateTime.now());
  int streakAt(DateTime now) {
    final last = _prefs.getString(_kLastActiveDay);
    final yesterday = _dayKey(DateTime(now.year, now.month, now.day - 1));
    final recoverable = shields > 0 &&
        last == _dayKey(DateTime(now.year, now.month, now.day - 2));
    return last == _dayKey(now) || last == yesterday || recoverable
        ? _prefs.getInt(_kStreak) ?? 0
        : 0;
  }

  int get bestStreak =>
      (_prefs.getInt('best_streak') ?? 0) > (_prefs.getInt(_kStreak) ?? 0)
          ? _prefs.getInt('best_streak')!
          : (_prefs.getInt(_kStreak) ?? 0);

  Future<bool> _updateStreak(DateTime now) async {
    final today = _dayKey(now);
    final last = _prefs.getString(_kLastActiveDay);

    if (last == today) return false; // déjà compté aujourd'hui

    final previousBest = bestStreak;
    final yesterday = _dayKey(DateTime(now.year, now.month, now.day - 1));
    final protected = shields > 0 &&
        last == _dayKey(DateTime(now.year, now.month, now.day - 2));
    if (protected) {
      await _prefs.setInt('streak_shields', shields - 1);
      await _prefs
          .setStringList('protected_days', [...protectedDays, yesterday]);
    }
    if (last == yesterday || protected) {
      await _prefs.setInt(_kStreak, (_prefs.getInt(_kStreak) ?? 0) + 1);
    } else {
      await _prefs.setInt(_kStreak, 1); // série rompue → repart à 1
    }
    await _prefs.setString(_kLastActiveDay, today);
    await _prefs.setInt(
        'best_streak', previousBest > bestStreak ? previousBest : bestStreak);
    return protected;
  }

  String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  // ── Réglages ──────────────────────────────────────────────
  int get inactivityMinutes => _prefs.getInt(_kInactivityMinutes) ?? 45;
  Future<void> setInactivityMinutes(int v) =>
      _prefs.setInt(_kInactivityMinutes, v);

  bool get monitoringEnabled => _prefs.getBool(_kMonitoringEnabled) ?? false;
  Future<void> setMonitoringEnabled(bool v) =>
      _prefs.setBool(_kMonitoringEnabled, v);

  bool get discreetOnly => _prefs.getBool(_kDiscreetOnly) ?? false;
  Future<void> setDiscreetOnly(bool v) => _prefs.setBool(_kDiscreetOnly, v);

  bool get onboarded => _prefs.getBool(_kOnboarded) ?? false;
  Future<void> setOnboarded(bool v) => _prefs.setBool(_kOnboarded, v);

  /// Code langue choisi par l'utilisateur ('en', 'fr'…), ou null si on
  /// suit la langue du système.
  String? get languageCode {
    final v = _prefs.getString(_kLanguage);
    return (v == null || v.isEmpty) ? null : v;
  }

  Future<void> setLanguageCode(String? code) async {
    if (code == null || code.isEmpty) {
      await _prefs.remove(_kLanguage);
    } else {
      await _prefs.setString(_kLanguage, code);
    }
  }

  /// Nombre de pas qu'il faut faire pour reset le compteur d'inactivité.
  /// Par défaut 10 — assez pour distinguer un vrai déplacement d'un
  /// simple geste, mais assez court pour ne pas être frustrant.
  int get stepsToReset => _prefs.getInt(_kStepsToReset) ?? 10;
  Future<void> setStepsToReset(int v) => _prefs.setInt(_kStepsToReset, v);

  // ── Plages horaires de travail ─────────────────────────────
  // Quand activé, les rappels ne sont envoyés QUE pendant la plage définie,
  // et uniquement les jours actifs (lun=1, mar=2 … dim=7).

  bool get scheduleEnabled => _prefs.getBool(_kScheduleEnabled) ?? false;
  Future<void> setScheduleEnabled(bool v) =>
      _prefs.setBool(_kScheduleEnabled, v);

  int get startHour => _prefs.getInt(_kStartHour) ?? 9;
  int get startMinute => _prefs.getInt(_kStartMinute) ?? 0;
  int get endHour => _prefs.getInt(_kEndHour) ?? 18;
  int get endMinute => _prefs.getInt(_kEndMinute) ?? 0;

  Future<void> setStartTime(int h, int m) async {
    await _prefs.setInt(_kStartHour, h);
    await _prefs.setInt(_kStartMinute, m);
  }

  Future<void> setEndTime(int h, int m) async {
    await _prefs.setInt(_kEndHour, h);
    await _prefs.setInt(_kEndMinute, m);
  }

  /// Jours actifs (1=lundi, 7=dimanche). Par défaut : lun-ven.
  Set<int> get activeDays {
    final raw = _prefs.getString(_kActiveDays) ?? '1,2,3,4,5';
    return raw.split(',').where((v) => v.isNotEmpty).map(int.parse).toSet();
  }

  Future<void> setActiveDays(Set<int> days) async {
    final sorted = days.toList()..sort();
    await _prefs.setString(_kActiveDays, sorted.join(','));
  }

  /// Indique si le moment [now] est dans la plage de surveillance active.
  /// Si les horaires sont désactivés, retourne toujours true.
  bool isWithinSchedule(DateTime now) {
    if (!scheduleEnabled) return true;

    // Jour de la semaine : DateTime.weekday va de 1 (lundi) à 7 (dimanche).
    if (!activeDays.contains(now.weekday)) return false;

    final start = startHour * 60 + startMinute;
    final end = endHour * 60 + endMinute;
    final cur = now.hour * 60 + now.minute;

    // Cas standard : plage du même jour (ex. 9h–18h)
    if (start < end) return cur >= start && cur < end;
    // Cas plage chevauchant minuit (ex. 22h–06h) — peu probable au travail
    // mais on gère.
    return cur >= start || cur < end;
  }
}
