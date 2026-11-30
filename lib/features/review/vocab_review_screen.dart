import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import '../../core/srs.dart';
import '../../core/theme.dart';
import '../../data/vocab_dao.dart';

/// English vocabulary review, kept separate from Quran revision.
class VocabReviewScreen extends ConsumerStatefulWidget {
  const VocabReviewScreen({super.key});
  @override
  ConsumerState<VocabReviewScreen> createState() => _VocabReviewState();
}

class _VocabReviewState extends ConsumerState<VocabReviewScreen> {
  List<VocabCard>? queue;
  int i = 0;
  bool revealed = false;
  final counts = {Rating.difficult: 0, Rating.medium: 0, Rating.easy: 0};

  @override
  void initState() {
    super.initState();
    ref.read(vocabProvider).due().then((v) {
      if (mounted) setState(() => queue = v);
    });
  }

  Future<void> _rate(VocabCard c, Rating r) async {
    await ref.read(vocabProvider).review(c, r);
    await ref.read(studyDaysProvider).add(words: 1);
    setState(() {
      counts[r] = counts[r]! + 1;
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
      body = const Center(child: Text('No words due. Save words while you read.'));
    } else if (i >= q.length) {
      body = Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.check_circle, size: 64, color: AppColors.sage),
          const SizedBox(height: 12),
          Text('${q.length} words reviewed',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Easy ${counts[Rating.easy]} · Medium ${counts[Rating.medium]} · Difficult ${counts[Rating.difficult]}'),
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
      final c = q[i];
      body = ListView(padding: const EdgeInsets.all(20), children: [
        LinearProgressIndicator(
          value: i / q.length,
          color: AppColors.sage,
          backgroundColor: AppColors.softGreen,
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(children: [
              Text(c.word, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700)),
              if (revealed) ...[
                const Divider(height: 32),
                Text(c.meaningNative ?? '—', style: const TextStyle(fontSize: 22)),
                if (c.surah != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text('Quran ${c.surah}:${c.ayah}',
                        style: const TextStyle(color: AppColors.textSecondary)),
                  ),
              ],
            ]),
          ),
        ),
        const SizedBox(height: 16),
        if (!revealed)
          OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: () => setState(() => revealed = true),
            child: const Text('Show meaning'),
          )
        else
          Row(children: [
            for (final (r, label) in [
              (Rating.difficult, 'Difficult'),
              (Rating.medium, 'Medium'),
              (Rating.easy, 'Easy'),
            ])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 60)),
                    onPressed: () => _rate(c, r),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(label, style: const TextStyle(fontSize: 13)),
                      Text('${Srs.steps[Srs.nextStep(c.step, r)]} d',
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    ]),
                  ),
                ),
              ),
          ]),
      ]);
    }
    return Scaffold(appBar: AppBar(title: const Text('Vocabulary review')), body: body);
  }
}
