import 'package:flutter/material.dart';

import '../data/exercises.dart';
import '../services/break_content.dart';
import '../models/exercise.dart';
import '../services/localization_helper.dart';
import '../theme/app_theme.dart';

class ExercisesListScreen extends StatefulWidget {
  const ExercisesListScreen({super.key});

  @override
  State<ExercisesListScreen> createState() => _ExercisesListScreenState();
}

class _ExercisesListScreenState extends State<ExercisesListScreen> {
  bool? _discreet;
  bool _legacy = false;

  @override
  Widget build(BuildContext context) {
    final items = kExercises
        .where((e) =>
            (_legacy ? !e.isGuidedBreak : e.isGuidedBreak) &&
            (_discreet == null || e.discreet == _discreet))
        .toList();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: WiggleTheme.bgGradient),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded,
                          color: WiggleTheme.textPrimary),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Text(context.l10n.exercises, style: WiggleTheme.heading),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                    breakText(
                        context,
                        'Des pauses de 1 à 3 min. Les durées sont proposées, pas une prescription. La marche répétée est mieux étayée que les mouvements de confort assis.',
                        'Suggested 1–3 minute breaks, not a prescription. Repeated walking has stronger evidence than seated comfort movements.'),
                    style: WiggleTheme.body),
              ),
              SwitchListTile(
                title: Text(breakText(context, 'Micro-exercices historiques',
                    'Original micro-exercises')),
                subtitle: Text(breakText(
                    context,
                    'Formats courts, sans validation individuelle',
                    'Short formats, not individually validated')),
                value: _legacy,
                onChanged: (v) => setState(() => _legacy = v),
              ),
              SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _chip(context.l10n.all, _discreet == null,
                          () => setState(() => _discreet = null)),
                      _chip(
                          breakText(context, 'Discrets au bureau',
                              'Discreet at work'),
                          _discreet == true,
                          () => setState(() => _discreet = true)),
                      _chip(
                          breakText(context, 'Dynamiques / Moins discrets',
                              'Dynamic / Less discreet'),
                          _discreet == false,
                          () => setState(() => _discreet = false)),
                    ],
                  )),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemCount: items.length,
                  itemBuilder: (_, i) => _card(
                      items[i], Localizations.localeOf(context).languageCode),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, bool active, VoidCallback onTap, {Color? color}) {
    final c = color ?? WiggleTheme.primary;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: active ? c.withValues(alpha: 0.22) : WiggleTheme.surface,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: active ? c : Colors.transparent,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: active ? c : WiggleTheme.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(Exercise ex, String lang) {
    return Card(
      color: WiggleTheme.surface,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context).pop(ex),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${ex.emoji}  ${exerciseName(ex, lang)}',
                style: WiggleTheme.heading),
            const SizedBox(height: 8),
            Text(
                '${ex.durationSeconds ~/ 60 > 0 ? "${ex.durationSeconds ~/ 60} min" : "${ex.durationSeconds} s"} · ${ex.discreet ? "🤫" : "🚶"}',
                style: WiggleTheme.body),
            if (ex.isGuidedBreak) ...[
              const SizedBox(height: 8),
              Text(evidenceLabel(context, ex.evidence),
                  style: TextStyle(color: ex.category.color)),
              const SizedBox(height: 6),
              Text(lang == 'fr' ? ex.benefit : ex.englishBenefit,
                  style: WiggleTheme.body),
            ],
          ]),
        ),
      ),
    );
  }
}
