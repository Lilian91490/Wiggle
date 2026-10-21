import 'package:flutter/material.dart';

import '../generated_localizations/localized_content.dart';
import 'localization_helper.dart';

import '../data/badges.dart';
import '../theme/app_theme.dart';
import 'storage_service.dart';

/// Sert à détecter les badges nouvellement débloqués et à présenter
/// la pop-up festive.
class BadgeService {
  BadgeService._();
  static final BadgeService instance = BadgeService._();

  /// Retourne les badges actuellement débloqués selon les stats courantes.
  List<WiggleBadge> unlockedBadges() {
    final s = StorageService.instance;
    return kBadges.where((b) => _isUnlocked(b, s)).toList();
  }

  bool _isUnlocked(WiggleBadge b, StorageService s) {
    switch (b.kind) {
      case BadgeKind.totalBreaks:
        return s.totalBreaks >= b.threshold;
      case BadgeKind.streak:
        return s.bestStreak >= b.threshold;
      case BadgeKind.uniqueExercises:
        return s.triedExercises.length >= b.threshold;
    }
  }

  /// Renvoie les badges qui viennent d'être débloqués (pas encore vus).
  List<WiggleBadge> newlyUnlocked() {
    final seen = StorageService.instance.seenBadges;
    return unlockedBadges().where((b) => !seen.contains(b.id)).toList();
  }

  /// Affiche un dialogue festif pour chaque nouveau badge,
  /// puis les marque comme vus.
  Future<void> showAnyNewBadge(BuildContext context) async {
    final fresh = newlyUnlocked();
    for (final badge in fresh) {
      if (!context.mounted) return;
      await _showBadgeDialog(context, badge);
      await StorageService.instance.markBadgeSeen(badge.id);
    }
  }

  Future<void> _showBadgeDialog(BuildContext context, WiggleBadge badge) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _BadgeUnlockDialog(badge: badge),
    );
  }
}

class _BadgeUnlockDialog extends StatefulWidget {
  const _BadgeUnlockDialog({required this.badge});
  final WiggleBadge badge;

  @override
  State<_BadgeUnlockDialog> createState() => _BadgeUnlockDialogState();
}

class _BadgeUnlockDialogState extends State<_BadgeUnlockDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.badge.color;
    return Dialog(
      backgroundColor: WiggleTheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 32, 28, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '✨ ${context.l10n.badgeUnlocked} ✨',
              style: TextStyle(color: c, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 18),
            // Halo animé
            ScaleTransition(
              scale: CurvedAnimation(
                parent: _ctrl,
                curve: Curves.elasticOut,
              ),
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [c.withValues(alpha: 0.4), Colors.transparent],
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  widget.badge.emoji,
                  style: const TextStyle(fontSize: 72),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              LocalizedContent.badgeName(widget.badge.id,
                  Localizations.localeOf(context).languageCode),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: WiggleTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              LocalizedContent.badgeDescription(widget.badge.id,
                  Localizations.localeOf(context).languageCode),
              style: WiggleTheme.body.copyWith(fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: c,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  context.l10n.great,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
