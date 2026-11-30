import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import '../../core/srs.dart';
import '../../core/theme.dart';
import '../../data/ayah_progress_dao.dart';

/// Quran revision. Text stays hidden until the user chooses to reveal it.
class AyahReviewScreen extends ConsumerStatefulWidget {
  const AyahReviewScreen({super.key});
  @override
  ConsumerState<AyahReviewScreen> createState() => _AyahReviewState();
}

class _AyahReviewState extends ConsumerState<AyahReviewScreen> {
  List<AyahKey>? queue;
  int i = 0;
  bool revealed = false;

  @override
  void initState() {
    super.initState();
    ref.read(ayahProgressProvider).due().then((v) {
      if (mounted) setState(() => queue = v);
    });
  }

  Future<void> _rate(AyahKey k, Rating r) async {
    await ref.read(ayahProgressProvider).review(k.surah, k.ayah, r);
    setState(() {
      i++;
      revealed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = queue;
    Widget body;
    if (q == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (q.isEmpty) {
      body = const Center(child: Text('Nothing due today.'));
    } else if (i >= q.length) {
      body = Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.check_circle, size: 64, color: AppColors.sage),
          const SizedBox(height: 12),
          Text('${q.length} Ayahs reviewed',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(160, 48)),
            onPressed: () {
              ref.invalidate(dashboardProvider);
              Navigator.pop(context);
            },
            child: const Text('Done'),
          ),
        ]),
      );
    } else {
      final k = q[i];
      final data = ref.watch(ayahProvider(k));
      body = ListView(padding: const EdgeInsets.all(20), children: [
        Text('Ayah ${i + 1} of ${q.length} · ${k.surah}:${k.ayah}',
            style: const TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: revealed
                ? Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(data.valueOrNull?.arabic ?? '—',
                        textAlign: TextAlign.center, style: quranTextStyle),
                  )
                : const Center(child: Text('Recite from memory, then reveal.')),
          ),
        ),
        const SizedBox(height: 16),
        if (!revealed)
          OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: () => setState(() => revealed = true),
            child: const Text('Reveal Ayah'),
          )
        else ...[
          const Text('How sure were you?', textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Row(children: [
            for (final (r, label) in [
              (Rating.difficult, 'Needs work'),
              (Rating.medium, 'Mostly'),
              (Rating.easy, 'Confident'),
            ])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
                    onPressed: () => _rate(k, r),
                    child: Text(label, style: const TextStyle(fontSize: 13)),
                  ),
                ),
              ),
          ]),
        ],
      ]);
    }
    return Scaffold(appBar: AppBar(title: const Text('Quran revision')), body: body);
  }
}
