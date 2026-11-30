import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Widget _drop(String value, List<(String, String)> opts, ValueChanged<String> on) =>
      DropdownButton<String>(
        value: value,
        underline: const SizedBox.shrink(),
        items: [for (final o in opts) DropdownMenuItem(value: o.$1, child: Text(o.$2))],
        onChanged: (v) => v == null ? null : on(v),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final c = ref.read(settingsProvider.notifier);
    const langs = [('ar', 'العربية'), ('en', 'English'), ('tr', 'Türkçe')];

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(
          child: Column(children: [
            ListTile(
              title: const Text('Interface language'),
              trailing: _drop(s.uiLang, langs, (v) => c.save(s.copyWith(uiLang: v))),
            ),
            ListTile(
              title: const Text('Translation language'),
              trailing: _drop(s.translationLang, langs, (v) => c.save(s.copyWith(translationLang: v))),
            ),
            ListTile(
              title: const Text('English level'),
              trailing: _drop(
                s.englishLevel,
                const [
                  ('beginner', 'Beginner'),
                  ('elementary', 'Elementary'),
                  ('intermediate', 'Intermediate'),
                  ('advanced', 'Advanced'),
                ],
                (v) => c.save(s.copyWith(englishLevel: v)),
              ),
            ),
            ListTile(
              title: const Text('Daily goal'),
              trailing: _drop(
                '${s.dailyGoalMinutes}',
                [for (final g in [5, 10, 15, 20, 30]) ('$g', '$g min')],
                (v) => c.save(s.copyWith(dailyGoalMinutes: int.parse(v))),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Quran font size', style: TextStyle(fontWeight: FontWeight.w600)),
              Slider(
                value: s.quranFontScale,
                min: 0.8,
                max: 1.6,
                divisions: 8,
                onChanged: (v) => c.save(s.copyWith(quranFontScale: v)),
              ),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Center(
                  child: Text('بِسْمِ ٱللَّهِ',
                      style: quranTextStyle.copyWith(fontSize: 34 * s.quranFontScale)),
                ),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
            title: const Text('Delete all my data'),
            subtitle: const Text('Progress, saved words and notes on this device'),
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Delete all progress?'),
                  content: const Text('This cannot be undone.'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel')),
                    FilledButton(
                      style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (ok == true) {
                await ref.read(dbProvider).wipe();
                ref.invalidate(dashboardProvider);
              }
            },
          ),
        ),
      ]),
    );
  }
}
