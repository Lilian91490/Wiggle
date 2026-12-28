/// Pure, deterministic rules. No ad callback may call this engine.
class DailyMission {
  const DailyMission(this.kind, this.progress, this.target);
  final int kind;
  final int progress;
  final int target;
  bool get complete => progress >= target;
  String title(bool fr) => switch (kind) {
        0 => fr
            ? '3 pauses discrètes avant 14 h'
            : '3 discreet breaks before 2 pm',
        1 => fr
            ? 'Découvre 2 mouvements différents'
            : 'Explore 2 different movements',
        _ => fr
            ? 'Une pause le matin et une l’après-midi'
            : 'A break in the morning and afternoon',
      };
  static DailyMission forDay(DateTime now, Map<String, dynamic> day) {
    final kind = DateTime.utc(now.year, now.month, now.day)
            .difference(DateTime.utc(2026))
            .inDays %
        3;
    final progress = switch (kind) {
      0 => day['discreetBefore14'] as int? ?? 0,
      1 => (day['exercises'] as List? ?? []).length,
      _ => (day['periods'] as List? ?? []).length,
    };
    return DailyMission(kind, progress, kind == 0 ? 3 : 2);
  }
}

class BreakReward {
  const BreakReward(
      {this.xp = 0,
      this.missionCompleted = false,
      this.levelUp = false,
      this.shieldUsed = false});
  final int xp;
  final bool missionCompleted;
  final bool levelUp;
  final bool shieldUsed;
}

class BodyBadge {
  const BodyBadge(
      this.id, this.emoji, this.fr, this.en, this.target, this.exercises);
  final String id, emoji, fr, en;
  final int target;
  final Set<String> exercises;
}

const bodyBadges = [
  BodyBadge('legs', '🦵', 'Jambes en mouvement', 'Legs in motion', 10, {
    'walk_break',
    'calf_break',
    'squat_break',
    'knee_break',
    'march_break',
    'stairs_break'
  }),
  BodyBadge('mobility', '🌀', 'Explorateur de mobilité', 'Mobility explorer', 8,
      {'ankle_break', 'shoulder_break', 'twist_break'}),
  BodyBadge('discreet', '🌿', 'Rituel discret', 'Discreet ritual', 12, {
    'calf_break',
    'glute_break',
    'ankle_break',
    'shoulder_break',
    'twist_break'
  }),
];
