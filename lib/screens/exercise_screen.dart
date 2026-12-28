import 'package:flutter/services.dart';
import '../services/engagement.dart';
import 'dart:async';
import 'package:flutter/material.dart';

import '../services/break_content.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import '../models/exercise.dart';
import '../services/badge_service.dart';
import '../services/home_screen_widget_service.dart';
import '../services/localization_helper.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_button.dart';

/// Écran plein affiché quand l'utilisateur lance un exercice.
/// Compte à rebours circulaire + consigne + validation.
class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({super.key, required this.exercise});

  final Exercise exercise;

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller;
  Timer? _ticker;
  late int _remaining;
  bool _started = false;
  bool _done = false;
  bool _paused = false;
  bool _saving = false;
  BreakReward _reward = const BreakReward();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _remaining = widget.exercise.durationSeconds;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: widget.exercise.durationSeconds),
    );
  }

  void _start() {
    if (_remaining <= 0 || (_started && !_paused)) return;
    setState(() {
      _started = true;
      _paused = false;
    });
    _controller.forward();
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() {
        _remaining--;
        if (_remaining <= 0) {
          t.cancel();
          _controller.stop();
        }
      });
    });
  }

  void _pause() {
    _ticker?.cancel();
    _controller.stop();
    setState(() => _paused = true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _started && !_done && !_paused) {
      _pause();
    }
  }

  Future<void> _finish() async {
    if (_saving || _done) return;
    setState(() => _saving = true);
    _reward = await StorageService.instance.incrementBreaks(
      seconds: widget.exercise.durationSeconds,
      active: widget.exercise.breaksSitting,
      discreet: widget.exercise.discreet,
      exerciseId: widget.exercise.id,
    );
    await StorageService.instance.markExerciseTried(widget.exercise.id);
    // Native integrations must not prevent saving a completed break.
    unawaited(HomeScreenWidgetService.instance.push());
    try {
      FlutterForegroundTask.sendDataToTask('break_completed');
    } catch (_) {}
    if (!mounted) return;
    setState(() => _done = true);
    if (!MediaQuery.of(context).disableAnimations) {
      unawaited(HapticFeedback.lightImpact());
    }
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) BadgeService.instance.showAnyNewBadge(context);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ex = widget.exercise;
    final accent = ex.category.color;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: WiggleTheme.bgGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: _done ? _buildDone(accent) : _buildActive(ex, accent),
          ),
        ),
      ),
    );
  }

  Widget _buildActive(Exercise ex, Color accent) {
    final lang = Localizations.localeOf(context).languageCode;
    return ListView(
      children: [
        Align(
          alignment: Alignment.topRight,
          child: IconButton(
            icon: const Icon(Icons.close, color: WiggleTheme.textSecondary),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
        const SizedBox(height: 24),
        Text(ex.emoji, style: const TextStyle(fontSize: 72)),
        const SizedBox(height: 16),
        Text(exerciseName(ex, lang),
            style: WiggleTheme.title, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            breakText(
                context,
                ex.discreet
                    ? 'Discrets au bureau'
                    : 'Dynamiques / Moins discrets',
                ex.discreet ? 'Discreet at work' : 'Dynamic / Less discreet'),
            style: TextStyle(color: accent, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 28),
        Text(
          exerciseInstruction(ex, lang),
          style: WiggleTheme.body.copyWith(fontSize: 17),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        if (ex.isGuidedBreak && !_started) ...[
          Text(lang == 'fr' ? ex.benefit : ex.englishBenefit,
              style: WiggleTheme.body),
          ExpansionTile(
            title: Text(evidenceLabel(context, ex.evidence)),
            children: [
              Padding(
                  padding: const EdgeInsets.all(12),
                  child: SelectableText(ex.source))
            ],
          ),
          Text(
              breakText(
                  context,
                  'Respire normalement. Arrête en cas de douleur, vertige ou malaise. Adapte le mouvement à tes capacités.',
                  'Breathe normally. Stop if you feel pain, dizziness or unwell. Adapt the movement to your abilities.'),
              style: WiggleTheme.body),
          const SizedBox(height: 20),
        ],
        // Cercle de progression + compteur
        SizedBox(
          width: 180,
          height: 180,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 180,
                height: 180,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (_, __) => CircularProgressIndicator(
                    value: _started ? 1 - _controller.value : 1,
                    strokeWidth: 10,
                    backgroundColor: WiggleTheme.surface,
                    valueColor: AlwaysStoppedAnimation(accent),
                  ),
                ),
              ),
              Text(
                '$_remaining',
                style: TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        if (_remaining == 0)
          GradientButton(
            label: breakText(
                context, 'J’ai réalisé cette pause', 'I completed this break'),
            icon: Icons.check_rounded,
            onPressed: () {
              if (!_saving) _finish();
            },
          )
        else if (!_started || _paused)
          GradientButton(
            label: _paused
                ? breakText(context, 'Reprendre', 'Resume')
                : context.l10n.letsGo,
            icon: Icons.play_arrow_rounded,
            onPressed: _start,
          )
        else
          TextButton.icon(
            onPressed: _pause,
            icon: const Icon(Icons.pause),
            label: Text(breakText(context, 'Faire une pause', 'Pause')),
          ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildDone(Color accent) {
    return ListView(
      key: const ValueKey('completed-break'),
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.7, end: 1),
          duration: Duration(
              milliseconds: MediaQuery.of(context).disableAnimations ? 0 : 450),
          curve: Curves.easeOutBack,
          builder: (_, value, child) =>
              Transform.scale(scale: value, child: child),
          child:
              const Center(child: Text('🎉', style: TextStyle(fontSize: 90))),
        ),
        const SizedBox(height: 20),
        Text(context.l10n.wellDone, style: WiggleTheme.title),
        const SizedBox(height: 12),
        Text(
          breakText(
              context,
              'Pause enregistrée. ${StorageService.instance.todayBreaks} aujourd’hui. Chaque reprise compte.',
              'Break saved. ${StorageService.instance.todayBreaks} today. Every fresh start counts.'),
          style: WiggleTheme.body.copyWith(fontSize: 17),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 18),
        Text('+${_reward.xp} XP',
            style: WiggleTheme.title, textAlign: TextAlign.center),
        if (_reward.missionCompleted)
          Text(
              breakText(
                  context,
                  '✨ Défi du jour réussi ! Bonus inclus : 20 XP.',
                  '✨ Daily mission complete! Includes 20 bonus XP.'),
              textAlign: TextAlign.center),
        if (_reward.levelUp)
          Text(
              breakText(
                  context,
                  '🚀 Nouveau niveau ! Ta régularité prend forme.',
                  '🚀 Level up! Your consistency is growing.'),
              textAlign: TextAlign.center),
        if (_reward.shieldUsed)
          Text(
              breakText(context, '🛡️ Hier protégé. Aucune activité inventée.',
                  '🛡️ Yesterday protected. No activity credit added.'),
              textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Text(
            breakText(
                context,
                [
                  'Une pause pour toi. Et une de plus dans ton histoire.',
                  'Petit mouvement, belle régularité.',
                  'Tu viens de faire une place au mouvement.'
                ][StorageService.instance.totalBreaks % 3],
                [
                  'A moment for you. Another step in your story.',
                  'Small movement, steady progress.',
                  'You just made room for movement.'
                ][StorageService.instance.totalBreaks % 3]),
            textAlign: TextAlign.center),
        const SizedBox(height: 24),
        GradientButton(
          label: context.l10n.finish,
          icon: Icons.check_rounded,
          onPressed: () => Navigator.of(context).pop(true),
          gradient: const LinearGradient(
            colors: [WiggleTheme.secondary, Color(0xFF04A57A)],
          ),
        ),
      ],
    );
  }
}
