import 'package:flutter/material.dart';
import '../services/ad_service.dart';
import '../services/break_content.dart';
import '../services/storage_service.dart';

class RewardCard extends StatefulWidget {
  const RewardCard({super.key, this.onChanged});
  final VoidCallback? onChanged;
  @override
  State<RewardCard> createState() => _RewardCardState();
}

class _RewardCardState extends State<RewardCard> {
  bool _busy = false;
  @override
  void initState() {
    super.initState();
    AdService.instance.refreshPrivacyRequirement().then((_) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _watch() async {
    final consent = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
              title: Text(breakText(ctx, 'Débloquer le décor Jardin',
                  'Unlock the Garden decoration')),
              content: Text(breakText(
                  ctx,
                  'Regarder une publicité débloque le décor de ta carte d’objectifs. Aucun exercice ni point d’activité n’est ajouté. Tu peux aussi le gagner gratuitement avec 3 jours actifs cette semaine.',
                  'Watch an ad to unlock your goal card decoration. No exercise or activity credit is added. You can also earn it free with 3 active days this week.')),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(breakText(ctx, 'Pas maintenant', 'Not now'))),
                TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(breakText(ctx, 'Regarder', 'Watch'))),
              ],
            ));
    if (consent != true || !mounted) return;
    setState(() => _busy = true);
    final outcome = await AdService.instance.unlockGarden(
        isActive: () =>
            mounted && (ModalRoute.of(context)?.isCurrent ?? false));
    if (!mounted) return;
    setState(() => _busy = false);
    widget.onChanged?.call();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
      outcome == RewardOutcome.earned
          ? breakText(
              context, 'Décor Jardin débloqué !', 'Garden decoration unlocked!')
          : breakText(
              context,
              'Aucun bonus ajouté. Tes exercices restent disponibles.',
              'No bonus added. Your exercises remain available.'),
    )));
  }

  @override
  Widget build(BuildContext context) {
    final s = StorageService.instance;
    return Card(
        child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    breakText(
                        context, '🌿 Décor Jardin', '🌿 Garden decoration'),
                    style: Theme.of(context).textTheme.titleLarge),
                if (s.gardenUnlocked)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(breakText(context, 'Utiliser sur mes objectifs',
                        'Use on my goals')),
                    value: s.gardenSelected,
                    onChanged: (v) async {
                      await s.selectGarden(v);
                      if (mounted) setState(() {});
                      widget.onChanged?.call();
                    },
                  )
                else ...[
                  Text(breakText(
                      context,
                      'Bonus facultatif : 3 jours actifs cette semaine ou une publicité.',
                      'Optional bonus: 3 active days this week or an ad.')),
                  TextButton(
                      onPressed: s.activeDaysThisWeek() < 3 || _busy
                          ? null
                          : () async {
                              await s.unlockGarden();
                              if (mounted) setState(() {});
                              widget.onChanged?.call();
                            },
                      child: Text(breakText(
                          context, 'Obtenir gratuitement', 'Claim for free'))),
                  if (AdService.instance.available)
                    TextButton.icon(
                      onPressed: _busy ? null : _watch,
                      icon: const Icon(Icons.ondemand_video),
                      label: Text(_busy
                          ? breakText(context, 'Chargement…', 'Loading…')
                          : breakText(context, 'Publicité : débloquer le décor',
                              'Ad: unlock the decoration')),
                    ),
                ],
                if (AdService.instance.privacyRequired)
                  TextButton(
                      onPressed: _busy
                          ? null
                          : () => AdService.instance.privacyOptions(),
                      child: Text(breakText(
                          context,
                          'Choix de confidentialité publicitaire',
                          'Advertising privacy choices'))),
              ],
            )));
  }
}
