import 'dart:math';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Gère l'initialisation et l'envoi des notifications locales.
///
/// Le rappel "bouge-toi" est une notification immédiate déclenchée par le
/// service de détection d'inactivité (voir [ActivityMonitor]).
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'wiggle_gentle_reminders_v2';
  static const String _channelName = 'Rappels Wiggle';
  static const String _channelDesc =
      'Te rappelle de bouger après une période d\'inactivité.';

  /// Callback déclenché quand l'utilisateur tape la notification.
  /// Branché sur la navigation dans main.dart.
  void Function(String? payload)? onTapped;

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const settings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        onTapped?.call(response.payload);
      },
    );

    // Création du canal Android (obligatoire API 26+).
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDesc,
        importance: Importance.defaultImportance,
      ),
    );

    _initialized = true;
  }

  /// Demande les permissions (Android 13+ et iOS).
  Future<bool> requestPermissions() async {
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final iosImpl = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();

    final androidGranted =
        await androidImpl?.requestNotificationsPermission() ?? true;
    final iosGranted = await iosImpl?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        true;

    return androidGranted && iosGranted;
  }

  // Punchlines par langue. Le service tourne dans un isolate sans accès au
  // contexte Flutter, donc pas de context.l10n ici : traductions embarquées.
  static const Map<String, List<String>> _punchlinesByLang = {
    'fr': [
      'Une pause de mouvement ? Choisis un exercice adapté à ton moment.',
      'Deux minutes pour marcher tranquillement, si le moment te convient.'
    ],
    'en': [
      'Time for a movement break? Choose what suits you.',
      'Two minutes of easy walking, when it works for you.'
    ],
    'es': ['¿Una pausa para moverte? Elige el momento que te convenga.'],
    'de': ['Zeit für eine Bewegungspause? Wähle einen passenden Moment.'],
    'it': ['Una pausa di movimento? Scegli il momento adatto a te.'],
    'pt': ['Uma pausa para se mexer? Escolha um momento adequado.'],
  };

  static const Map<String, String> _titleByLang = {
    'fr': 'C\'est l\'heure de bouger ! 💪',
    'en': 'Time to move! 💪',
    'es': 'Hora de moverse! 💪',
    'de': 'Zeit, sich zu bewegen! 💪',
    'it': 'È ora di muoversi! 💪',
    'pt': 'Hora de se mexer! 💪',
  };

  /// Notification immédiate quand l'inactivité est détectée.
  /// [lang] = code langue passé par le moniteur via le data store.
  Future<void> showMoveReminder([String lang = 'en']) async {
    final lines = _punchlinesByLang[lang] ?? _punchlinesByLang['en']!;
    final title = _titleByLang[lang] ?? _titleByLang['en']!;
    final body = lines[Random().nextInt(lines.length)];

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      category: AndroidNotificationCategory.reminder,
      styleInformation: BigTextStyleInformation(''),
    );
    const iosDetails = DarwinNotificationDetails(
      interruptionLevel: InterruptionLevel.active,
    );

    await _plugin.show(
      100,
      title,
      body,
      const NotificationDetails(android: androidDetails, iOS: iosDetails),
      payload: 'open_exercise',
    );
  }

  Future<void> cancelAll() => _plugin.cancelAll();
}
