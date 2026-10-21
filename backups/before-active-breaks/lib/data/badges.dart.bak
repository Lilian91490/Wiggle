import 'package:flutter/material.dart';

/// ─────────────────────────────────────────────────────────────────────────
/// SYSTÈME DE BADGES & NIVEAUX
///
/// Conception :
/// • Les badges sont déclenchés par des seuils sur trois métriques :
///   - total de pauses (BadgeKind.totalBreaks)
///   - série de jours consécutifs (BadgeKind.streak)
///   - exercices différents essayés (BadgeKind.uniqueExercises)
/// • Le niveau est calculé à partir du total de pauses (formule simple,
///   accélération douce pour ne pas frustrer).
/// • Tout est calculé à la volée : aucun stockage spécifique des badges
///   "débloqués" sauf un flag d'affichage déjà-vu pour la pop-up.
/// ─────────────────────────────────────────────────────────────────────────

enum BadgeKind { totalBreaks, streak, uniqueExercises }

class WiggleBadge {
  const WiggleBadge({
    required this.id,
    required this.emoji,
    required this.name,
    required this.description,
    required this.kind,
    required this.threshold,
    required this.color,
  });

  final String id;
  final String emoji;
  final String name;
  final String description;
  final BadgeKind kind;
  final int threshold;
  final Color color;
}

/// Catalogue de badges. Ordonné par seuil croissant dans chaque kind.
const List<WiggleBadge> kBadges = [
  // ── Total de pauses ─────────────────────────────────────────
  WiggleBadge(
    id: 'first_step',
    emoji: '🥾',
    name: 'Premier pas',
    description: 'Ta toute première pause. Bienvenue !',
    kind: BadgeKind.totalBreaks,
    threshold: 1,
    color: Color(0xFF06D6A0),
  ),
  WiggleBadge(
    id: 'wake_up_butt',
    emoji: '🍑',
    name: 'Le réveille-fesses',
    description: '10 pauses : tes fesses commencent à respirer.',
    kind: BadgeKind.totalBreaks,
    threshold: 10,
    color: Color(0xFFFF6B35),
  ),
  WiggleBadge(
    id: 'office_marathoner',
    emoji: '🏃',
    name: 'Marathonien du bureau',
    description: '50 pauses : tu es lancé !',
    kind: BadgeKind.totalBreaks,
    threshold: 50,
    color: Color(0xFF7B6CF6),
  ),
  WiggleBadge(
    id: 'centurion',
    emoji: '💯',
    name: 'Centurion',
    description: '100 pauses : respect.',
    kind: BadgeKind.totalBreaks,
    threshold: 100,
    color: Color(0xFFFFD60A),
  ),
  WiggleBadge(
    id: 'wiggle_legend',
    emoji: '👑',
    name: 'Légende Wiggle',
    description: '500 pauses. Tu es au-dessus du commun des mortels.',
    kind: BadgeKind.totalBreaks,
    threshold: 500,
    color: Color(0xFFFF4D6D),
  ),

  // ── Série de jours ──────────────────────────────────────────
  WiggleBadge(
    id: 'streak_3',
    emoji: '🔥',
    name: 'Petite étincelle',
    description: '3 jours de suite. La flamme s\'allume.',
    kind: BadgeKind.streak,
    threshold: 3,
    color: Color(0xFFFF6B35),
  ),
  WiggleBadge(
    id: 'streak_7',
    emoji: '🌟',
    name: 'Une semaine au top',
    description: '7 jours d\'affilée. Habitude installée.',
    kind: BadgeKind.streak,
    threshold: 7,
    color: Color(0xFFFFD60A),
  ),
  WiggleBadge(
    id: 'streak_30',
    emoji: '🏆',
    name: 'Mois parfait',
    description: '30 jours. Là c\'est du sérieux.',
    kind: BadgeKind.streak,
    threshold: 30,
    color: Color(0xFF7B6CF6),
  ),
  WiggleBadge(
    id: 'streak_100',
    emoji: '💎',
    name: 'Diamant brut',
    description: '100 jours sans faillir. Inarrêtable.',
    kind: BadgeKind.streak,
    threshold: 100,
    color: Color(0xFF00D4FF),
  ),

  // ── Variété d'exercices ─────────────────────────────────────
  WiggleBadge(
    id: 'explorer_5',
    emoji: '🧭',
    name: 'Explorateur',
    description: 'Tu as essayé 5 exercices différents.',
    kind: BadgeKind.uniqueExercises,
    threshold: 5,
    color: Color(0xFF06D6A0),
  ),
  WiggleBadge(
    id: 'collector_15',
    emoji: '🎒',
    name: 'Collectionneur',
    description: '15 exercices essayés. Tu varies les plaisirs.',
    kind: BadgeKind.uniqueExercises,
    threshold: 15,
    color: Color(0xFF7B6CF6),
  ),
  WiggleBadge(
    id: 'full_dex',
    emoji: '📚',
    name: 'Wigglopédiste',
    description: 'Tu as essayé les 44 exercices !',
    kind: BadgeKind.uniqueExercises,
    threshold: 44,
    color: Color(0xFFFFD60A),
  ),
];

/// ─────────────────────────────────────────────────────────────────────────
/// NIVEAUX
///
/// Formule choisie : niveau N atteint à pauses = N * (N + 1) / 2 * 3.
/// → Niveau 1 : 3 pauses, niveau 5 : 45, niveau 10 : 165, niveau 20 : 630.
/// Progression rapide au début (gratifiant), plus lente ensuite (engageant).
/// ─────────────────────────────────────────────────────────────────────────

class LevelInfo {
  const LevelInfo({
    required this.level,
    required this.currentBreaks,
    required this.breaksForCurrentLevel,
    required this.breaksForNextLevel,
    required this.title,
  });

  final int level;
  final int currentBreaks;
  final int breaksForCurrentLevel;
  final int breaksForNextLevel;
  final String title;

  /// Progression vers le niveau suivant (0.0 à 1.0).
  double get progress {
    final span = breaksForNextLevel - breaksForCurrentLevel;
    if (span <= 0) return 1;
    final done = currentBreaks - breaksForCurrentLevel;
    return (done / span).clamp(0, 1).toDouble();
  }

  int get breaksToNext => (breaksForNextLevel - currentBreaks).clamp(0, 99999);

  /// Index du palier de titre (0..7), pour retrouver la traduction.
  /// Doit suivre EXACTEMENT les seuils de Levels._titleFor.
  int get tier {
    if (level == 0) return 0;
    if (level < 3) return 1;
    if (level < 6) return 2;
    if (level < 10) return 3;
    if (level < 15) return 4;
    if (level < 25) return 5;
    if (level < 40) return 6;
    return 7;
  }
}

class Levels {
  static int _breaksRequiredFor(int level) {
    if (level <= 0) return 0;
    return level * (level + 1) ~/ 2 * 3;
  }

  static LevelInfo compute(int totalBreaks) {
    int lvl = 0;
    while (_breaksRequiredFor(lvl + 1) <= totalBreaks) {
      lvl++;
    }
    return LevelInfo(
      level: lvl,
      currentBreaks: totalBreaks,
      breaksForCurrentLevel: _breaksRequiredFor(lvl),
      breaksForNextLevel: _breaksRequiredFor(lvl + 1),
      title: _titleFor(lvl),
    );
  }

  static String _titleFor(int level) {
    if (level == 0) return 'Limace endormie 🐌';
    if (level < 3) return 'Apprenti remueur';
    if (level < 6) return 'Bougeur du dimanche';
    if (level < 10) return 'Wiggler confirmé';
    if (level < 15) return 'Maître du mouvement';
    if (level < 25) return 'Sensei sédentaire-killer';
    if (level < 40) return 'Demi-dieu du wiggle';
    return 'Wiggle légendaire 👑';
  }
}
