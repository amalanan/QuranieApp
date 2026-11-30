import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/app_database.dart';
import '../data/ayah_progress_dao.dart';
import '../data/quran_repository.dart';
import '../data/study_days_dao.dart';
import '../data/vocab_dao.dart';

final dbProvider = Provider((_) => AppDatabase.instance);
final ayahProgressProvider = Provider((r) => AyahProgressDao(r.watch(dbProvider)));
final vocabProvider = Provider((r) => VocabDao(r.watch(dbProvider)));
final studyDaysProvider = Provider((r) => StudyDaysDao(r.watch(dbProvider)));
final quranProvider = Provider((_) => QuranRepository());

final ayahProvider = FutureProvider.family<AyahText?, AyahKey>(
    (ref, k) => ref.watch(quranProvider).ayah(k.surah, k.ayah));

class Dashboard {
  Dashboard(this.minutesToday, this.streak, this.dueAyahs, this.dueWords);
  final int minutesToday, streak, dueAyahs, dueWords;
}

/// Call `ref.invalidate(dashboardProvider)` after any write.
final dashboardProvider = FutureProvider<Dashboard>((ref) async {
  final days = ref.watch(studyDaysProvider);
  return Dashboard(
    await days.minutesToday(),
    await days.streak(),
    (await ref.watch(ayahProgressProvider).due()).length,
    (await ref.watch(vocabProvider).due()).length,
  );
});
