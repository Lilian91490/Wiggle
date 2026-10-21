import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'generated_localizations/app_localizations.dart';

import 'data/active_breaks.dart';
import 'screens/exercise_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'services/home_screen_widget_service.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

/// Clé de navigation globale : permet d'ouvrir un écran depuis le callback
/// de notification, hors de tout BuildContext.
final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Foreground task : indispensable avant toute interaction avec le service.
  FlutterForegroundTask.initCommunicationPort();

  await StorageService.instance.init();
  await NotificationService.instance.init();
  await HomeScreenWidgetService.instance.push();

  // Quand l'utilisateur tape la notif "bouge-toi", on lance un exercice.
  NotificationService.instance.onTapped = (payload) {
    if (payload == 'open_exercise') {
      _openSurpriseExercise();
    }
  };

  runApp(const WiggleApp());
}

void _openSurpriseExercise() {
  final pool = StorageService.instance.discreetOnly
      ? kActiveBreaks.where((e) => e.discreet).toList()
      : kActiveBreaks;
  final ex = pool[Random().nextInt(pool.length)];
  navigatorKey.currentState?.push(
    MaterialPageRoute(builder: (_) => ExerciseScreen(exercise: ex)),
  );
}

class WiggleApp extends StatefulWidget {
  const WiggleApp({super.key});

  @override
  State<WiggleApp> createState() => _WiggleAppState();
}

class _WiggleAppState extends State<WiggleApp> {
  // null = on suit la langue du téléphone (résolue par Flutter via
  // localeResolutionCallback). Un Locale = choix explicite de l'utilisateur.
  Locale? _locale;

  static const _supported = [
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('de'),
    Locale('it'),
    Locale('pt'),
  ];

  @override
  void initState() {
    super.initState();
    // Recharge le choix de langue mémorisé, s'il existe.
    final saved = StorageService.instance.languageCode;
    if (saved != null) {
      _locale = Locale(saved);
    }
  }

  void setLocale(Locale? locale) {
    setState(() => _locale = locale);
    // Persiste le choix (null = revenir à la langue du système).
    StorageService.instance.setLanguageCode(locale?.languageCode);
  }

  @override
  Widget build(BuildContext context) {
    // WithForegroundTask permet au service de survivre proprement.
    return WithForegroundTask(
      child: MaterialApp(
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        title: 'Wiggle',
        theme: WiggleTheme.dark,
        locale: _locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: _supported,
        // Si la langue du téléphone n'est pas supportée, on retombe sur l'anglais.
        localeResolutionCallback: (deviceLocale, supported) {
          if (_locale != null) return _locale;
          if (deviceLocale != null) {
            for (final l in supported) {
              if (l.languageCode == deviceLocale.languageCode) return l;
            }
          }
          return const Locale('en');
        },
        home: StorageService.instance.onboarded
            ? HomeScreen(onSetLocale: setLocale)
            : OnboardingScreen(onSetLocale: setLocale),
      ),
    );
  }
}
