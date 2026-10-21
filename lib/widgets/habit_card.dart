import 'package:flutter/material.dart';
import '../services/break_content.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class HabitCard extends StatefulWidget {
  const HabitCard({super.key});
  @override
  State<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<HabitCard> {
  @override
  Widget build(BuildContext context) {
    final s = StorageService.instance;
    final days = s.activeDaysThisWeek();
    return Card(
      color: s.gardenSelected ? const Color(0xFF153C32) : WiggleTheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
              breakText(
                  context, '🌱 Tes petits objectifs', '🌱 Your small goals'),
              style: WiggleTheme.heading),
          const SizedBox(height: 12),
          Text(breakText(
              context,
              'Aujourd’hui : ${s.todayBreaks} / ${s.dailyGoal} pauses',
              'Today: ${s.todayBreaks} / ${s.dailyGoal} breaks')),
          const SizedBox(height: 8),
          LinearProgressIndicator(
              value: (s.todayBreaks / s.dailyGoal).clamp(0, 1)),
          const SizedBox(height: 8),
          Text(
              breakText(
                  context,
                  '${s.todaySeconds ~/ 60} min guidées · ${s.todayActiveBreaks} pauses debout déclarées',
                  '${s.todaySeconds ~/ 60} guided min · ${s.todayActiveBreaks} reported standing breaks'),
              style: WiggleTheme.body),
          const SizedBox(height: 12),
          Text(breakText(
              context,
              'Cette semaine : $days / 4 jours avec une pause',
              'This week: $days / 4 days with a break')),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: (days / 4).clamp(0, 1)),
          const SizedBox(height: 12),
          Text(breakText(context, 'Objectif quotidien, à ton rythme :',
              'Daily goal, at your own pace:')),
          Wrap(
              spacing: 8,
              children: [1, 3, 6]
                  .map((goal) => ChoiceChip(
                        label: Text('$goal'),
                        selected: s.dailyGoal == goal,
                        onSelected: (_) async {
                          await s.setDailyGoal(goal);
                          if (mounted) setState(() {});
                        },
                      ))
                  .toList()),
          Text(
              breakText(
                  context,
                  'Répartis tes pauses dans la journée. Ces objectifs aident à démarrer ; ils ne sont pas une dose médicale. Un jour manqué ? Reprends simplement.',
                  'Spread breaks throughout your day. These starter goals are not a medical dose. Missed a day? Simply start again.'),
              style: WiggleTheme.body),
        ]),
      ),
    );
  }
}
