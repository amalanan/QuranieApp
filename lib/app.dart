import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/settings.dart';
import 'core/theme.dart';
import 'features/ayah/ayah_screen.dart';
import 'features/home/home_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/review/ayah_review_screen.dart';
import 'features/review/vocab_review_screen.dart';
import 'features/settings/settings_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(
      settingsProvider.select((s) => s.onboardingDone), (_, __) =>
  refresh
      .value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    refreshListenable: refresh,
    redirect: (_, state) {
      final done = ref
          .read(settingsProvider)
          .onboardingDone;
      final atOnboarding = state.matchedLocation == '/onboarding';
      if (!done && !atOnboarding) return '/onboarding';
      if (done && atOnboarding) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
      GoRoute(
          path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
      GoRoute(
          path: '/review/ayahs', builder: (_, __) => const AyahReviewScreen()),
      GoRoute(
          path: '/review/vocab', builder: (_, __) => const VocabReviewScreen()),
      GoRoute(
        path: '/ayah/:s/:a',
        builder: (_, st) =>
            AyahScreen(
              surah: int.parse(st.pathParameters['s']!),
              ayah: int.parse(st.pathParameters['a']!),
            ),
      ),
    ],
  );
});

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    return MaterialApp.router(
      title: 'Quran and English',
      theme: buildTheme(),
      locale: Locale(s.uiLang),
      supportedLocales: const [Locale('en'), Locale('ar'), Locale('tr')],
      routerConfig: ref.watch(routerProvider),
    );
  }
}
