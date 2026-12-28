import '../services/engagement.dart';
import '../services/break_content.dart';
import '../widgets/reward_card.dart';
import '../widgets/habit_card.dart';
import 'package:flutter/material.dart';

import '../data/badges.dart';
import '../generated_localizations/localized_content.dart';
import '../services/badge_service.dart';
import '../services/localization_helper.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  @override
  Widget build(BuildContext context) {
    final s = StorageService.instance;
    final lang = Localizations.localeOf(context).languageCode;
    final level = Levels.compute(s.totalBreaks);
    final unlockedIds =
        BadgeService.instance.unlockedBadges().map((b) => b.id).toSet();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: WiggleTheme.bgGradient),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: WiggleTheme.textPrimary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Text(context.l10n.myProgress, style: WiggleTheme.heading),
                ],
              ),
              const SizedBox(height: 12),

              // ── Carte de niveau ──
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: WiggleTheme.heroGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: WiggleTheme.glow(WiggleTheme.primary),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${context.l10n.level} ',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${level.level}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 44,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      LocalizedContent.levelTitle(level.tier, lang),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 18),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: level.progress,
                        minHeight: 10,
                        backgroundColor: Colors.white24,
                        valueColor: const AlwaysStoppedAnimation(Colors.white),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      level.breaksToNext == 0
                          ? context.l10n.maxLevelReached
                          : '${level.breaksToNext} ${context.l10n.breaksToNextLevel}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),
              const HabitCard(),
              RewardCard(onChanged: () => setState(() {})),
              Text(
                  breakText(context, 'Ta collection mouvement',
                      'Your movement collection'),
                  style: WiggleTheme.heading),
              Text(breakText(
                  context,
                  'Des badges de pratique, pas une évaluation de santé.',
                  'Practice badges, not a health assessment.')),
              ...bodyBadges.map((b) {
                final count = s.badgeProgress(b);
                return ListTile(
                  leading: Text(count >= b.target ? b.emoji : '🔒',
                      style: const TextStyle(fontSize: 28)),
                  title: Text(lang == 'fr' ? b.fr : b.en),
                  subtitle: Text('${count.clamp(0, b.target)} / ${b.target}'),
                  trailing: count >= b.target
                      ? const Icon(Icons.check_circle,
                          color: WiggleTheme.secondary)
                      : null,
                );
              }),
              Text(context.l10n.badges, style: WiggleTheme.heading),
              const SizedBox(height: 14),

              // ── Grille de badges ──
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.78,
                ),
                itemCount: kBadges.length,
                itemBuilder: (_, i) {
                  final b = kBadges[i];
                  final unlocked = unlockedIds.contains(b.id);
                  return _badgeCard(b, unlocked, lang);
                },
              ),

              const SizedBox(height: 24),
              Center(
                child: Text(
                  '${unlockedIds.length} / ${kBadges.length} ${context.l10n.unlockedCount}',
                  style: WiggleTheme.body,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _badgeCard(WiggleBadge b, bool unlocked, String lang) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: WiggleTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: unlocked ? b.color : Colors.transparent,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Opacity(
            opacity: unlocked ? 1 : 0.25,
            child: Text(b.emoji, style: const TextStyle(fontSize: 42)),
          ),
          const SizedBox(height: 6),
          Text(
            LocalizedContent.badgeName(b.id, lang),
            style: TextStyle(
              color: unlocked
                  ? WiggleTheme.textPrimary
                  : WiggleTheme.textSecondary,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
