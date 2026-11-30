import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';

const _langs = [('ar', 'العربية'), ('en', 'English'), ('tr', 'Türkçe')];
const _levels = [
  ('beginner', 'Beginner'),
  ('elementary', 'Elementary'),
  ('intermediate', 'Intermediate'),
  ('advanced', 'Advanced'),
];
const _goals = [5, 10, 15, 20, 30];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingState();
}

class _OnboardingState extends ConsumerState<OnboardingScreen> {
  int step = 0;
  AppSettings? draft;

  Widget _chips<T>(List<(T, String)> opts, T value, ValueChanged<T> onPick) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final o in opts)
            ChoiceChip(
              label: Text(o.$2),
              selected: o.$1 == value,
              onSelected: (_) => onPick(o.$1),
            ),
        ],
      );

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Text(t,
            style: const TextStyle(
                fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkGreen)),
      );

  @override
  Widget build(BuildContext context) {
    final d = draft ??= ref.read(settingsProvider);
    void set(AppSettings n) => setState(() => draft = n);

    final pages = <Widget>[
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Your languages',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
        _label('INTERFACE'),
        _chips(_langs, d!.uiLang, (v) => set(d.copyWith(uiLang: v))),
        _label('TRANSLATION LANGUAGE'),
        _chips(_langs, d.translationLang, (v) => set(d.copyWith(translationLang: v))),
        const SizedBox(height: 20),
        Card(
          color: AppColors.softGreen,
          child: const Padding(
            padding: EdgeInsets.all(14),
            child: Text('Quranic text always stays in Arabic. Translations appear separately.'),
          ),
        ),
      ]),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Your English level',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
        _label('LEVEL'),
        _chips(_levels, d?.englishLevel, (v) => set(d!.copyWith(englishLevel: v))),
      ]),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Set a daily goal',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
        _label('MINUTES PER DAY'),
        _chips([for (final g in _goals) (g, '$g min')], d!.dailyGoalMinutes,
            (v) => set(d!.copyWith(dailyGoalMinutes: v))),
        const SizedBox(height: 20),
        Text('Small and steady works best. You can change this later in Settings.',
            style: const TextStyle(color: AppColors.textSecondary)),
      ]),
    ];

    final last = step == pages.length - 1;
    return Scaffold(
      appBar: AppBar(
        leading: step == 0
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => setState(() => step--),
              ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Expanded(child: SingleChildScrollView(child: pages[step])),
            FilledButton(
              onPressed: () {
                if (!last) {
                  setState(() => step++);
                } else {
                  ref.read(settingsProvider.notifier).save(d.copyWith(onboardingDone: true));
                }
              },
              child: Text(last ? 'Start learning' : 'Continue'),
            ),
          ]),
        ),
      ),
    );
  }
}
