import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../data/ayah_progress_dao.dart';

class AyahScreen extends ConsumerWidget {
  const AyahScreen({super.key, required this.surah, required this.ayah});
  final int surah, ayah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = AyahKey(surah, ayah);
    final data = ref.watch(ayahProvider(key));
    final scale = ref.watch(settingsProvider).quranFontScale;

    return Scaffold(
      appBar: AppBar(title: Text('Surah $surah · Ayah $ayah')),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load this Ayah: $e')),
        data: (a) {
          if (a == null) return const Center(child: Text('Ayah not in the bundled data.'));
          return ListView(padding: const EdgeInsets.all(20), children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(a.arabic,
                      textAlign: TextAlign.center,
                      style: quranTextStyle.copyWith(fontSize: 34 * scale)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (a.translation != null)
              Card(
                child: ListTile(
                  title: Text(a.translation!),
                  subtitle: const Text('Sahih International'),
                ),
              ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () async {
                await ref.read(ayahProgressProvider).markStudied(surah, ayah);
                await ref.read(studyDaysProvider).add(ayahs: 1);
                ref.invalidate(dashboardProvider);
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Mark as understood'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: () async {
                await ref
                    .read(ayahProgressProvider)
                    .setStatus(surah, ayah, MemorizationStatus.learning);
                ref.invalidate(dashboardProvider);
              },
              child: const Text('Start memorizing'),
            ),
          ]);
        },
      ),
    );
  }
}
