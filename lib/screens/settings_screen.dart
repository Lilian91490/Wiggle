import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../generated_localizations/app_localizations.dart';
import '../services/activity_monitor.dart';
import '../services/localization_helper.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  final void Function(Locale?)? onSetLocale;

  const SettingsScreen({super.key, this.onSetLocale});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static final Uri _privacyPolicyUri =
      Uri.parse('https://lilian91490.github.io/Wiggle/privacy-policy.html');

  late int _minutes;
  late int _steps;
  late bool _discreetOnly;
  late bool _scheduleEnabled;
  late TimeOfDay _start;
  late TimeOfDay _end;
  late Set<int> _days;

  static const _options = [15, 30, 45, 60, 90];
  static const _stepOptions = [5, 10, 20, 50];
  static const _dayLabels = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

  @override
  void initState() {
    super.initState();
    final s = StorageService.instance;
    _minutes = s.inactivityMinutes;
    _steps = s.stepsToReset;
    _discreetOnly = s.discreetOnly;
    _scheduleEnabled = s.scheduleEnabled;
    _start = TimeOfDay(hour: s.startHour, minute: s.startMinute);
    _end = TimeOfDay(hour: s.endHour, minute: s.endMinute);
    _days = s.activeDays;
  }

  Future<void> _setMinutes(int m) async {
    setState(() => _minutes = m);
    await StorageService.instance.setInactivityMinutes(m);
    await _restartIfRunning();
  }

  Future<void> _setSteps(int n) async {
    setState(() => _steps = n);
    await StorageService.instance.setStepsToReset(n);
    await _restartIfRunning();
  }

  Future<void> _restartIfRunning() async {
    if (await ActivityMonitor.instance.isRunning) {
      final s = StorageService.instance;
      final lang = mounted
          ? Localizations.localeOf(context).languageCode
          : 'en';
      await ActivityMonitor.instance.start(
        inactivityMinutes: s.inactivityMinutes,
        stepsToReset: s.stepsToReset,
        scheduleEnabled: s.scheduleEnabled,
        startMinutesOfDay: s.startHour * 60 + s.startMinute,
        endMinutesOfDay: s.endHour * 60 + s.endMinute,
        activeDays: s.activeDays,
        langCode: lang,
      );
    }
  }

  Future<void> _toggleSchedule(bool v) async {
    setState(() => _scheduleEnabled = v);
    await StorageService.instance.setScheduleEnabled(v);
    await _restartIfRunning();
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _start : _end,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: WiggleTheme.primary,
            surface: WiggleTheme.surface,
          ),
        ),
        child: child!,
      ),
    );
    if (picked == null) return;

    setState(() {
      if (isStart) {
        _start = picked;
      } else {
        _end = picked;
      }
    });
    if (isStart) {
      await StorageService.instance.setStartTime(picked.hour, picked.minute);
    } else {
      await StorageService.instance.setEndTime(picked.hour, picked.minute);
    }
    await _restartIfRunning();
  }

  Future<void> _toggleDay(int day) async {
    setState(() {
      if (_days.contains(day)) {
        _days.remove(day);
      } else {
        _days.add(day);
      }
    });
    await StorageService.instance.setActiveDays(_days);
    await _restartIfRunning();
  }

  String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _openPrivacyPolicy() async {
    try {
      final opened = await launchUrl(
        _privacyPolicyUri,
        mode: LaunchMode.externalApplication,
      );
      if (!opened) _showPrivacyPolicyError();
    } on PlatformException {
      _showPrivacyPolicyError();
    }
  }

  void _showPrivacyPolicyError() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.privacyPolicyOpenError)),
    );
  }

  Future<void> _showLanguagePicker() async {
    final l10n = AppLocalizations.of(context)!;
    final languages = [
      ('en', '🇬🇧 ${l10n.english}', const Locale('en')),
      ('es', '🇪🇸 ${l10n.spanish}', const Locale('es')),
      ('fr', '🇫🇷 ${l10n.french}', const Locale('fr')),
      ('de', '🇩🇪 ${l10n.german}', const Locale('de')),
      ('it', '🇮🇹 ${l10n.italian}', const Locale('it')),
      ('pt', '🇵🇹 ${l10n.portuguese}', const Locale('pt')),
    ];

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: WiggleTheme.surface,
        title: Text(
          l10n.language,
          style: const TextStyle(color: WiggleTheme.textPrimary),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: languages
                .map((lang) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: GestureDetector(
                        onTap: () {
                          widget.onSetLocale?.call(lang.$3);
                          Navigator.pop(ctx);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: WiggleTheme.bg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: WiggleTheme.primary.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  lang.$2,
                                  style: const TextStyle(
                                    color: WiggleTheme.textPrimary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.check_rounded,
                                color: WiggleTheme.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: WiggleTheme.bgGradient),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: WiggleTheme.textPrimary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Text(l10n.settings, style: WiggleTheme.heading),
                ],
              ),
              const SizedBox(height: 16),

              // ── Seuil d'inactivité ──
              Text(l10n.notifyAfter,
                  style: WiggleTheme.body.copyWith(fontSize: 15)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _options.map((m) {
                  final active = m == _minutes;
                  return GestureDetector(
                    onTap: () => _setMinutes(m),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: active
                            ? WiggleTheme.primary.withValues(alpha: 0.2)
                            : WiggleTheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color:
                              active ? WiggleTheme.primary : Colors.transparent,
                        ),
                      ),
                      child: Text(
                        '$m ${l10n.minutes}',
                        style: TextStyle(
                          color: active
                              ? WiggleTheme.primary
                              : WiggleTheme.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 28),

              // ── Seuil de pas pour reset ──
              Text(l10n.resetAfterSteps,
                  style: WiggleTheme.body.copyWith(fontSize: 15)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _stepOptions.map((n) {
                  final active = n == _steps;
                  return GestureDetector(
                    onTap: () => _setSteps(n),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: active
                            ? WiggleTheme.secondary.withValues(alpha: 0.2)
                            : WiggleTheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: active
                              ? WiggleTheme.secondary
                              : Colors.transparent,
                        ),
                      ),
                      child: Text(
                        '$n ${l10n.steps}',
                        style: TextStyle(
                          color: active
                              ? WiggleTheme.secondary
                              : WiggleTheme.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: WiggleTheme.surface,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.schedule_rounded,
                            color: WiggleTheme.accent),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.workingHours,
                            style: const TextStyle(
                              color: WiggleTheme.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        Switch(
                          value: _scheduleEnabled,
                          activeThumbColor: WiggleTheme.accent,
                          onChanged: _toggleSchedule,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _scheduleEnabled
                          ? l10n.remindersOnlyDuringSchedule
                          : l10n.activateToLimitReminders,
                      style: WiggleTheme.body.copyWith(fontSize: 13),
                    ),
                    if (_scheduleEnabled) ...[
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: _timeButton(
                              label: l10n.start,
                              value: _fmt(_start),
                              onTap: () => _pickTime(isStart: true),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _timeButton(
                              label: l10n.end,
                              value: _fmt(_end),
                              onTap: () => _pickTime(isStart: false),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(l10n.activeDays,
                          style: WiggleTheme.body.copyWith(fontSize: 13)),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(7, (i) {
                          final day = i + 1; // 1 = lundi
                          final active = _days.contains(day);
                          return GestureDetector(
                            onTap: () => _toggleDay(day),
                            child: Container(
                              width: 36,
                              height: 36,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: active
                                    ? WiggleTheme.accent
                                    : Colors.transparent,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: active
                                      ? WiggleTheme.accent
                                      : WiggleTheme.textSecondary
                                          .withValues(alpha: 0.4),
                                ),
                              ),
                              child: Text(
                                _dayLabels[i],
                                style: TextStyle(
                                  color: active
                                      ? Colors.white
                                      : WiggleTheme.textSecondary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── Mode discret ──
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                decoration: BoxDecoration(
                  color: WiggleTheme.surface,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.discreetExercisesOnly,
                      style: const TextStyle(
                          color: WiggleTheme.textPrimary,
                          fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    l10n.discreetModeDescription,
                    style: WiggleTheme.body.copyWith(fontSize: 13),
                  ),
                  value: _discreetOnly,
                  activeThumbColor: WiggleTheme.secondary,
                  onChanged: (v) async {
                    setState(() => _discreetOnly = v);
                    await StorageService.instance.setDiscreetOnly(v);
                  },
                ),
              ),

              const SizedBox(height: 20),

              // ── Langue ──
              GestureDetector(
                onTap: _showLanguagePicker,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  decoration: BoxDecoration(
                    color: WiggleTheme.surface,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.language_rounded,
                              color: WiggleTheme.accent),
                          const SizedBox(width: 12),
                          Text(
                            l10n.language,
                            style: const TextStyle(
                              color: WiggleTheme.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const Icon(Icons.arrow_forward_rounded,
                          color: WiggleTheme.textSecondary),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Container(
                decoration: BoxDecoration(
                  color: WiggleTheme.surface,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.privacy_tip_outlined,
                    color: WiggleTheme.accent,
                  ),
                  title: Text(
                    l10n.privacyPolicy,
                    style: const TextStyle(
                      color: WiggleTheme.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.open_in_new_rounded,
                    color: WiggleTheme.textSecondary,
                  ),
                  onTap: _openPrivacyPolicy,
                ),
              ),

              const SizedBox(height: 20),

              // ── Info permissions ──
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: WiggleTheme.surface,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.info_outline_rounded,
                            color: WiggleTheme.accent, size: 20),
                        const SizedBox(width: 8),
                        Text(l10n.forMaximumReliability,
                            style: const TextStyle(
                                color: WiggleTheme.textPrimary,
                                fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.allowPermissions,
                      style: WiggleTheme.body.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () =>
                          ActivityMonitor.instance.requestPermissions(),
                      child: Text(l10n.checkPermissions),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _timeButton({
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: WiggleTheme.bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: WiggleTheme.accent.withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: WiggleTheme.body
                    .copyWith(fontSize: 12, color: WiggleTheme.textSecondary)),
            const SizedBox(height: 4),
            Text(value,
                style: const TextStyle(
                  color: WiggleTheme.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                )),
          ],
        ),
      ),
    );
  }
}
