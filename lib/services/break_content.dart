import 'package:flutter/material.dart';
import '../generated_localizations/localized_content.dart';
import '../models/exercise.dart';

/// New editorial content: French and English, English fallback elsewhere.
String breakText(BuildContext context, String fr, String en) =>
    Localizations.localeOf(context).languageCode == 'fr' ? fr : en;

String exerciseName(Exercise ex, String lang) => ex.isGuidedBreak
    ? (lang == 'fr' ? ex.name : ex.englishName)
    : LocalizedContent.exerciseName(ex.id, lang);

String exerciseInstruction(Exercise ex, String lang) => ex.isGuidedBreak
    ? (lang == 'fr' ? ex.instruction : ex.englishInstruction)
    : LocalizedContent.exerciseInstruction(ex.id, lang);

String evidenceLabel(BuildContext context, ExerciseEvidence? evidence) =>
    switch (evidence) {
      ExerciseEvidence.studied =>
        breakText(context, 'Protocole étudié', 'Studied protocol'),
      ExerciseEvidence.circuit => breakText(
          context, 'Issu d’un circuit étudié', 'From a studied circuit'),
      _ => breakText(context, 'Mobilité / adaptation', 'Mobility / adaptation'),
    };
