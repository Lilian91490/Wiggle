import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import '../data/badges.dart';
import 'storage_service.dart';

/// ─────────────────────────────────────────────────────────────────────────
/// HOME SCREEN WIDGET
///
/// Pousse les stats courantes (niveau, série, pauses du jour) vers le widget
/// Android. La logique d'affichage côté Kotlin lit ces clés dans les
/// SharedPreferences partagées par home_widget.
/// ─────────────────────────────────────────────────────────────────────────
class HomeScreenWidgetService {
  HomeScreenWidgetService._();
  static final HomeScreenWidgetService instance = HomeScreenWidgetService._();

  // Doit correspondre au nom du Provider Kotlin.
  static const String _androidProvider = 'WiggleWidgetProvider';

  static const _kLevel = 'wiggle_level';
  static const _kLevelTitle = 'wiggle_level_title';
  static const _kStreak = 'wiggle_streak';
  static const _kBreaks = 'wiggle_breaks';

  /// Pousse les valeurs courantes au widget et déclenche un refresh.
  Future<void> push() async {
    final s = StorageService.instance;
    final level = Levels.compute(s.totalBreaks);

    try {
      await HomeWidget.saveWidgetData<int>(_kLevel, level.level);
      await HomeWidget.saveWidgetData<String>(_kLevelTitle, level.title);
      await HomeWidget.saveWidgetData<int>(_kStreak, s.streak);
      await HomeWidget.saveWidgetData<int>(_kBreaks, s.totalBreaks);

      await HomeWidget.updateWidget(
        qualifiedAndroidName: 'com.wiggle.myapp.$_androidProvider',
        // Le name est utilisé en fallback / pour iOS.
        name: _androidProvider,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('Widget update failed: $e');
    }
  }
}
