import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/card_provider.dart';
import '../services/srs_service.dart';
import '../services/stats_service.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cards = context.watch<CardProvider>().cards;
    final s = context.watch<StatsService>();
    final nNew = cards.where(SrsService.isNew).length;
    final nLearning = cards.where(SrsService.isLearning).length;
    final nMastered = cards.where(SrsService.isMastered).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        ListTile(title: const Text('🆕 New'), trailing: Text('$nNew')),
        ListTile(title: const Text('📖 Learning'), trailing: Text('$nLearning')),
        ListTile(title: const Text('🏆 Mastered'), trailing: Text('$nMastered')),
        const Divider(),
        ListTile(title: const Text('🔥 Streak'), trailing: Text('${s.streak} days')),
        ListTile(
            title: Text('⭐ Level ${s.level}'),
            subtitle: LinearProgressIndicator(value: s.levelProgress),
            trailing: Text('${s.xp} XP')),
        ListTile(
          title: Text('🎯 Daily goal: ${s.todayCount} / ${s.dailyGoal}'),
          subtitle: LinearProgressIndicator(
              value: (s.todayCount / s.dailyGoal).clamp(0.0, 1.0)),
          trailing: PopupMenuButton<int>(
            onSelected: s.setGoal,
            itemBuilder: (_) => [5, 10, 20, 50]
                .map((g) => PopupMenuItem(value: g, child: Text('$g cards')))
                .toList(),
          ),
        ),
        if (s.goalReached) const Center(child: Text('✅ Goal reached today!')),
      ]),
    );
  }
}
