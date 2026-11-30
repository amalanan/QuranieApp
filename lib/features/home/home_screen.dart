import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dash = ref.watch(dashboardProvider);
    final goal = ref.watch(settingsProvider).dailyGoalMinutes;

    return Scaffold(
      body: SafeArea(
        child: dash.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Something went wrong: $e')),
          data: (d) => ListView(padding: const EdgeInsets.all(20), children: [
            Row(children: [
              const Expanded(
                child: Text('Ready for today?',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
              ),
              IconButton(
                tooltip: 'Settings',
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => context.push('/settings'),
              ),
            ]),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: SizedBox(
                  width: 48,
                  height: 48,
                  child: CircularProgressIndicator(
                    value: (d.minutesToday / goal).clamp(0, 1).toDouble(),
                    strokeWidth: 6,
                    color: AppColors.sage,
                    backgroundColor: AppColors.softGreen,
                  ),
                ),
                title: const Text('Daily goal'),
                subtitle: Text('${d.minutesToday} of $goal min today'),
                trailing: Text('${d.streak}-day streak'),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.push('/ayah/1/2'),
              child: const Text('Continue learning'),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                onTap: () => context.push('/review/ayahs'),
                title: const Text('Quran revision'),
                trailing: Text('${d.dueAyahs} due'),
              ),
            ),
            Card(
              child: ListTile(
                onTap: () => context.push('/review/vocab'),
                title: const Text('Vocabulary review'),
                trailing: Text('${d.dueWords} due'),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
