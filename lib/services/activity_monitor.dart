import 'reminder_policy.dart';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_activity_recognition/flutter_activity_recognition.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:pedometer/pedometer.dart';

import 'notification_service.dart';

/// ─────────────────────────────────────────────────────────────────────────
/// CŒUR DE WIGGLE : détection d'inactivité en arrière-plan.
///
/// STRATÉGIE COMBINÉE
/// ------------------
/// 1. PODOMÈTRE (principal) : on lit le compteur de pas du système. Dès
///    que l'utilisateur a fait N pas (par défaut 10) depuis la dernière
///    fois qu'on a vu un mouvement, on remet le compteur d'inactivité à
///    zéro. C'est fiable, économe en batterie (capteur dédié hardware),
///    et facile à comprendre pour l'utilisateur.
/// 2. ACTIVITY RECOGNITION (fallback) : si l'API détecte un mouvement
///    autre que la marche (vélo, voiture, course), on reset aussi —
///    parce que c'est clairement un déplacement.
///
/// NOTIF DU SERVICE = DISCRÈTE
/// ---------------------------
/// La notif permanente du foreground service est obligatoire sur Android
/// (règle système non-contournable). On la rend "MINIMUM importance"
/// pour qu'elle reste discrète : pas de son, pas de vibration, pas
/// d'animation, et souvent invisible dans la barre de statut.
/// ─────────────────────────────────────────────────────────────────────────

@pragma('vm:entry-point')
void startCallback() {
  FlutterForegroundTask.setTaskHandler(_InactivityTaskHandler());
}

class ActivityMonitor {
  ActivityMonitor._();
  static final ActivityMonitor instance = ActivityMonitor._();

  Future<void> requestPermissions() async {
    // Permission "activité physique" (utilisée par podomètre + activity reco).
    final current = await FlutterActivityRecognition.instance.checkPermission();
    if (current == ActivityPermission.DENIED) {
      await FlutterActivityRecognition.instance.requestPermission();
    }

    // Permissions du foreground service.
    final notif = await FlutterForegroundTask.checkNotificationPermission();
    if (notif != NotificationPermission.granted) {
      await FlutterForegroundTask.requestNotificationPermission();
    }
    if (!await FlutterForegroundTask.isIgnoringBatteryOptimizations) {
      await FlutterForegroundTask.requestIgnoreBatteryOptimization();
    }
  }

  void _initService() {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'wiggle_monitor',
        channelName: 'Wiggle',
        channelDescription:
            'Notification système, requise par Android pour la surveillance.',
        // ↓ IMPORTANCE MINIMUM : pas de son, pas de vibration, repliée
        //   tout en bas de la liste, sans badge sur l'icône d'app.
        channelImportance: NotificationChannelImportance.MIN,
        priority: NotificationPriority.MIN,
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: false,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(60 * 1000), // 1 min
        autoRunOnBoot: true,
        autoRunOnMyPackageReplaced: true,
        allowWakeLock: true,
        allowWifiLock: false,
      ),
    );
  }

  Future<bool> start({
    required int inactivityMinutes,
    required int stepsToReset,
    required bool scheduleEnabled,
    required int startMinutesOfDay,
    required int endMinutesOfDay,
    required Set<int> activeDays,
    String langCode = 'en',
  }) async {
    _initService();
    await requestPermissions();

    await FlutterForegroundTask.saveData(
      key: 'lang_code',
      value: langCode,
    );
    await FlutterForegroundTask.saveData(
      key: 'inactivity_minutes',
      value: inactivityMinutes,
    );
    await FlutterForegroundTask.saveData(
      key: 'steps_to_reset',
      value: stepsToReset,
    );
    await FlutterForegroundTask.saveData(
      key: 'schedule_enabled',
      value: scheduleEnabled,
    );
    await FlutterForegroundTask.saveData(
      key: 'schedule_start',
      value: startMinutesOfDay,
    );
    await FlutterForegroundTask.saveData(
      key: 'schedule_end',
      value: endMinutesOfDay,
    );
    await FlutterForegroundTask.saveData(
      key: 'active_days',
      value: (activeDays.toList()..sort()).join(','),
    );

    if (await FlutterForegroundTask.isRunningService) {
      final result = await FlutterForegroundTask.restartService();
      return result is ServiceRequestSuccess;
    }

    final result = await FlutterForegroundTask.startService(
      serviceId: 256,
      notificationTitle: 'Wiggle',
      notificationText: 'Surveillance active',
      callback: startCallback,
    );
    return result is ServiceRequestSuccess;
  }

  Future<bool> stop() async {
    final result = await FlutterForegroundTask.stopService();
    return result is ServiceRequestSuccess;
  }

  Future<bool> get isRunning => FlutterForegroundTask.isRunningService;
}

/// Tourne dans l'isolate du foreground service.
class _InactivityTaskHandler extends TaskHandler {
  StreamSubscription<Activity>? _activitySub;
  StreamSubscription<StepCount>? _stepSub;

  DateTime _lastMovement = DateTime.now();
  DateTime? _lastNotified;
  ReminderPolicy _reminders = ReminderPolicy();

  /// Compteur de pas système au moment du dernier reset.
  /// null avant qu'on n'ait reçu le premier StepCount.
  int? _stepsBaseline;

  int _inactivityMinutes = 45;
  int _stepsToReset = 10;
  bool _scheduleEnabled = false;
  int _scheduleStart = 9 * 60;
  int _scheduleEnd = 18 * 60;
  Set<int> _activeDays = {1, 2, 3, 4, 5};
  String _langCode = 'en';

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    await _loadConfig();

    // 1. Podomètre (source principale de "vrai déplacement")
    try {
      _stepSub = Pedometer.stepCountStream.handleError((_) {}).listen(_onSteps);
    } catch (e) {
      if (kDebugMode) debugPrint('Pedometer indisponible: $e');
    }

    // 2. Activity recognition (fallback : vélo, voiture, course)
    try {
      _activitySub = FlutterActivityRecognition.instance.activityStream
          .handleError((_) {})
          .listen(_onActivity);
    } catch (e) {
      if (kDebugMode) debugPrint('ActivityRecognition indisponible: $e');
    }
  }

  Future<void> _loadConfig() async {
    final inactivityRaw =
        await FlutterForegroundTask.getData(key: 'inactivity_minutes');
    if (inactivityRaw is int) {
      _inactivityMinutes = inactivityRaw;
    } else {
      _inactivityMinutes = 45;
    }

    final stepsRaw = await FlutterForegroundTask.getData(key: 'steps_to_reset');
    if (stepsRaw is int) {
      _stepsToReset = stepsRaw;
    } else {
      _stepsToReset = 10;
    }

    final scheduleRaw =
        await FlutterForegroundTask.getData(key: 'schedule_enabled');
    if (scheduleRaw is bool) {
      _scheduleEnabled = scheduleRaw;
    } else {
      _scheduleEnabled = false;
    }

    final startRaw = await FlutterForegroundTask.getData(key: 'schedule_start');
    if (startRaw is int) {
      _scheduleStart = startRaw;
    } else {
      _scheduleStart = 9 * 60;
    }

    final endRaw = await FlutterForegroundTask.getData(key: 'schedule_end');
    if (endRaw is int) {
      _scheduleEnd = endRaw;
    } else {
      _scheduleEnd = 18 * 60;
    }

    final activeDaysRaw =
        await FlutterForegroundTask.getData(key: 'active_days');
    final raw = activeDaysRaw is String ? activeDaysRaw : '1,2,3,4,5';
    _activeDays =
        raw.split(',').where((v) => v.isNotEmpty).map(int.parse).toSet();

    final langRaw = await FlutterForegroundTask.getData(key: 'lang_code');
    _langCode = langRaw is String ? langRaw : 'en';
    _reminders = ReminderPolicy(
      day: await FlutterForegroundTask.getData<String>(key: 'reminder_day') ??
          '',
      sent: await FlutterForegroundTask.getData<int>(key: 'reminder_sent') ?? 0,
      unanswered: await FlutterForegroundTask.getData<int>(
              key: 'reminder_unanswered') ??
          0,
    );
  }

  /// Reçoit le compteur de pas cumulé depuis le dernier reboot du téléphone.
  void _onSteps(StepCount event) {
    final current = event.steps;

    // Première lecture : on mémorise simplement la baseline.
    if (_stepsBaseline == null) {
      _stepsBaseline = current;
      return;
    }

    final diff = current - _stepsBaseline!;
    if (diff >= _stepsToReset) {
      _lastMovement = DateTime.now();
      _stepsBaseline = current;
      _acknowledge();
    }
  }

  /// Fallback : si l'utilisateur fait du vélo/voiture/course, on reset aussi.
  void _onActivity(Activity activity) {
    final isMoving = activity.type == ActivityType.RUNNING ||
        activity.type == ActivityType.ON_BICYCLE ||
        activity.type == ActivityType.IN_VEHICLE;
    if (isMoving && activity.confidence != ActivityConfidence.LOW) {
      _lastMovement = DateTime.now();
      _acknowledge();
    }
  }

  bool _isWithinSchedule(DateTime now) {
    if (!_scheduleEnabled) return true;
    if (!_activeDays.contains(now.weekday)) return false;
    final cur = now.hour * 60 + now.minute;
    if (_scheduleStart < _scheduleEnd) {
      return cur >= _scheduleStart && cur < _scheduleEnd;
    }
    return cur >= _scheduleStart || cur < _scheduleEnd;
  }

  @override
  Future<void> onRepeatEvent(DateTime timestamp) async {
    // Hors plage horaire : on dort, on ne notifie pas.
    if (!_isWithinSchedule(DateTime.now())) {
      FlutterForegroundTask.updateService(
        notificationTitle: 'Wiggle',
        notificationText: 'En veille (hors horaires)',
      );
      _lastMovement = DateTime.now();
      return;
    }

    final idleFor = DateTime.now().difference(_lastMovement);

    if (idleFor.inMinutes >= _inactivityMinutes) {
      final canNotify = _lastNotified == null ||
          DateTime.now().difference(_lastNotified!).inMinutes >=
              _inactivityMinutes;

      if (canNotify && _reminders.canNotify(DateTime.now())) {
        await NotificationService.instance.init();
        await NotificationService.instance.showMoveReminder(_langCode);
        _reminders.record(DateTime.now());
        await _saveReminders();
        _lastNotified = DateTime.now();
        _lastMovement = DateTime.now();
      }
    }

    // Notif discrète : juste le statut, pas de débordement.
    FlutterForegroundTask.updateService(
      notificationTitle: 'Wiggle',
      notificationText: 'Surveillance active',
    );
  }

  @override
  Future<void> onDestroy(DateTime timestamp) async {
    await _activitySub?.cancel();
    await _stepSub?.cancel();
  }

  @override
  void onReceiveData(Object data) {
    if (data == 'break_completed') {
      _lastMovement = DateTime.now();
      _acknowledge();
    }
  }

  void _acknowledge() {
    _reminders.acknowledge();
    unawaited(_saveReminders());
  }

  Future<void> _saveReminders() async {
    await FlutterForegroundTask.saveData(
        key: 'reminder_day', value: _reminders.day);
    await FlutterForegroundTask.saveData(
        key: 'reminder_sent', value: _reminders.sent);
    await FlutterForegroundTask.saveData(
        key: 'reminder_unanswered', value: _reminders.unanswered);
  }

  @override
  void onNotificationButtonPressed(String id) {}

  @override
  void onNotificationPressed() {
    FlutterForegroundTask.launchApp('/');
  }

  @override
  void onNotificationDismissed() {}
}
