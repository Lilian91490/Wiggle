import '../widgets/habit_card.dart';
import 'dart:math';
import 'package:flutter/material.dart';

import '../data/badges.dart';
import '../generated_localizations/localized_content.dart';
import '../data/active_breaks.dart';
import '../models/exercise.dart';
import '../services/activity_monitor.dart';
import '../services/localization_helper.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_button.dart';
import 'exercise_screen.dart';
import 'exercises_list_screen.dart';
import 'progress_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  final void Function(Locale?)? onSetLocale;

  const HomeScreen({super.key, this.onSetLocale});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _monitoring = false;

  @override
  void initState() {
    super.initState();
    _monitoring = StorageService.instance.monitoringEnabled;
    _syncServiceState();
  }

  Future<void> _syncServiceState() async {
    final running = await ActivityMonitor.instance.isRunning;
    if (mounted && running != _monitoring) {
      setState(() => _monitoring = running);
    }
  }

  Future<void> _toggleMonitoring(bool value) async {
    setState(() => _monitoring = value);
    await StorageService.instance.setMonitoringEnabled(value);

    if (!mounted) return;
    if (value) {
      final s = StorageService.instance;
      final lang = Localizations.localeOf(context).languageCode;
      final ok = await ActivityMonitor.instance.start(
        inactivityMinutes: s.inactivityMinutes,
        stepsToReset: s.stepsToReset,
        scheduleEnabled: s.scheduleEnabled,
        startMinutesOfDay: s.startHour * 60 + s.startMinute,
        endMinutesOfDay: s.endHour * 60 + s.endMinute,
        activeDays: s.activeDays,
        langCode: lang,
      );
      if (!ok && mounted) {
        setState(() => _monitoring = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.unableToStartMonitoring),
          ),
        );
      }
    } else {
      await ActivityMonitor.instance.stop();
    }
  }

  void _quickExercise() {
    final pool = StorageService.instance.discreetOnly
        ? kActiveBreaks.where((e) => e.discreet).toList()
        : kActiveBreaks;
    final ex = pool[Random().nextInt(pool.length)];
    _openExercise(ex);
  }

  Future<void> _openExercise(Exercise ex) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ExerciseScreen(exercise: ex)),
    );
    if (mounted) setState(() {}); // rafraîchit les stats
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final breaks = StorageService.instance.totalBreaks;
    final streak = StorageService.instance.streak;
    final level = Levels.compute(breaks);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: WiggleTheme.bgGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 24),
                _buildMonitorCard(),
                const SizedBox(height: 20),
                // Bandeau de niveau cliquable
                GestureDetector(
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ProgressScreen()),
                    );
                    if (mounted) setState(() {});
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: WiggleTheme.heroGradient,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: WiggleTheme.glow(WiggleTheme.primary),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: Colors.white24,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${level.level}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${l10n.levelLabel} ${level.level} · ${LocalizedContent.levelTitle(level.tier, Localizations.localeOf(context).languageCode)}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: level.progress,
                                  minHeight: 6,
                                  backgroundColor: Colors.white24,
                                  valueColor: const AlwaysStoppedAnimation(
                                      Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded,
                            color: Colors.white),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _statCard('🔥', '$streak', l10n.seriesDays),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _statCard('✅', '$breaks', l10n.totalBreaks),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                const HabitCard(),
                const SizedBox(height: 20),
                Text(l10n.quickMovePrompt, style: WiggleTheme.heading),
                const SizedBox(height: 14),
                GradientButton(
                  label: l10n.surpriseExercise,
                  icon: Icons.bolt_rounded,
                  onPressed: _quickExercise,
                ),
                const SizedBox(height: 12),
                GradientButton(
                  label: l10n.chooseExercise,
                  icon: Icons.grid_view_rounded,
                  gradient: const LinearGradient(
                    colors: [WiggleTheme.surface, Color(0xFF26264A)],
                  ),
                  onPressed: () async {
                    final picked = await Navigator.of(context).push<Exercise>(
                      MaterialPageRoute(
                        builder: (_) => const ExercisesListScreen(),
                      ),
                    );
                    if (picked != null) _openExercise(picked);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const Text('🤸', style: TextStyle(fontSize: 30)),
            const SizedBox(width: 8),
            ShaderMask(
              shaderCallback: (b) => WiggleTheme.heroGradient.createShader(b),
              child: const Text(
                'Wiggle',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.settings_rounded,
              color: WiggleTheme.textSecondary),
          onPressed: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => SettingsScreen(onSetLocale: widget.onSetLocale),
              ),
            );
            if (mounted) {
              setState(() =>
                  _monitoring = StorageService.instance.monitoringEnabled);
            }
          },
        ),
      ],
    );
  }

  Widget _buildMonitorCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: _monitoring
            ? const LinearGradient(
                colors: [Color(0xFF1A3A2E), Color(0xFF14142B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: _monitoring ? null : WiggleTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: _monitoring
              ? WiggleTheme.secondary.withValues(alpha: 0.5)
              : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: (_monitoring ? WiggleTheme.secondary : WiggleTheme.primary)
                  .withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _monitoring
                  ? Icons.visibility_rounded
                  : Icons.visibility_off_rounded,
              color: _monitoring ? WiggleTheme.secondary : WiggleTheme.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _monitoring
                      ? context.l10n.monitoringActive
                      : context.l10n.monitoringPaused,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: WiggleTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _monitoring
                      ? context.l10n.monitoringActiveDescription
                      : context.l10n.monitoringPausedDescription,
                  style: WiggleTheme.body.copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
          Switch(
            value: _monitoring,
            activeThumbColor: WiggleTheme.secondary,
            onChanged: _toggleMonitoring,
          ),
        ],
      ),
    );
  }

  Widget _statCard(String emoji, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      decoration: BoxDecoration(
        color: WiggleTheme.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 26)),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: WiggleTheme.textPrimary,
            ),
          ),
          Text(label, style: WiggleTheme.body.copyWith(fontSize: 12)),
        ],
      ),
    );
  }
}
