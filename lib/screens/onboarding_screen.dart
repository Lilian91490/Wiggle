import 'package:flutter/material.dart';

import '../services/activity_monitor.dart';
import '../services/localization_helper.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_button.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  final void Function(Locale?)? onSetLocale;

  const OnboardingScreen({super.key, this.onSetLocale});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  final _pages = const [
    _OnbData('🤸', 'Bouge plus, sans y penser',
        'Wiggle veille en arrière-plan et te repère quand tu restes trop longtemps immobile.'),
    _OnbData('⏱️', 'Une pause à ton rythme',
        'Choisis une pause guidée de 1 à 3 minutes, discrète ou dynamique. Commence petit, puis trouve ton rythme.'),
    _OnbData('🔥', 'Construis ta série',
        'Chaque pause compte. Enchaîne les jours et regarde ta série grimper !'),
  ];

  Future<void> _finish() async {
    // On demande les permissions au moment opportun, après l'explication.
    await NotificationService.instance.requestPermissions();
    await ActivityMonitor.instance.requestPermissions();
    await StorageService.instance.setOnboarded(true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => HomeScreen(onSetLocale: widget.onSetLocale),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isLast = _page == _pages.length - 1;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: WiggleTheme.bgGradient),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _pages.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (_, i) {
                    final p = _pages[i];
                    return Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(p.emoji, style: const TextStyle(fontSize: 96)),
                          const SizedBox(height: 36),
                          Text(p.title,
                              style: WiggleTheme.title,
                              textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          Text(p.body,
                              style: WiggleTheme.body.copyWith(fontSize: 16),
                              textAlign: TextAlign.center),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pages.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _page ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _page
                          ? WiggleTheme.primary
                          : WiggleTheme.surface,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: GradientButton(
                  label: isLast ? l10n.letsGoButton : l10n.nextButton,
                  onPressed: () {
                    if (isLast) {
                      _finish();
                    } else {
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnbData {
  const _OnbData(this.emoji, this.title, this.body);
  final String emoji;
  final String title;
  final String body;
}
