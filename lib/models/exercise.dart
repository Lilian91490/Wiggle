import 'package:flutter/material.dart';

/// Catégorie d'un exercice — sert au filtrage et à la couleur d'accent.
enum ExerciseCategory {
  energie('Énergie', Color(0xFFFF6B35)),
  detente('Détente', Color(0xFF4ECDC4)),
  posture('Posture', Color(0xFF7B6CF6)),
  cardio('Cardio', Color(0xFFFF4D6D)),
  discret('Discret au bureau', Color(0xFF06D6A0));

  const ExerciseCategory(this.label, this.color);
  final String label;
  final Color color;
}

enum ExerciseEvidence { studied, circuit, comfort }

/// Exercice historique ou pause guidée avec références.
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.emoji,
    required this.durationSeconds,
    required this.instruction,
    required this.category,
    this.discreet = false,
    this.evidence,
    this.benefit = '',
    this.source = '',
    this.englishName = '',
    this.englishInstruction = '',
    this.englishBenefit = '',
    this.breaksSitting = false,
  });

  final String id;
  final String name;
  final String emoji;
  final int durationSeconds;

  /// Consigne courte affichée pendant le compte à rebours.
  final String instruction;
  final ExerciseCategory category;

  /// Réalisable sans se faire remarquer en open space.
  final bool discreet;
  final ExerciseEvidence? evidence;
  final String benefit;
  final String source;
  final String englishName;
  final String englishInstruction;
  final String englishBenefit;
  final bool breaksSitting;
  bool get isGuidedBreak => evidence != null;
}
