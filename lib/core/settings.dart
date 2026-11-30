import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  const AppSettings({
    this.uiLang = 'en',
    this.translationLang = 'en',
    this.englishLevel = 'beginner',
    this.dailyGoalMinutes = 15,
    this.quranFontScale = 1.0,
    this.onboardingDone = false,
  });
  final String uiLang, translationLang, englishLevel;
  final int dailyGoalMinutes;
  final double quranFontScale;
  final bool onboardingDone;

  AppSettings copyWith({
    String? uiLang,
    String? translationLang,
    String? englishLevel,
    int? dailyGoalMinutes,
    double? quranFontScale,
    bool? onboardingDone,
  }) =>
      AppSettings(
        uiLang: uiLang ?? this.uiLang,
        translationLang: translationLang ?? this.translationLang,
        englishLevel: englishLevel ?? this.englishLevel,
        dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
        quranFontScale: quranFontScale ?? this.quranFontScale,
        onboardingDone: onboardingDone ?? this.onboardingDone,
      );
}

final sharedPrefsProvider =
    Provider<SharedPreferences>((_) => throw UnimplementedError('override in main'));

final settingsProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

class SettingsController extends Notifier<AppSettings> {
  late final SharedPreferences _p;

  @override
  AppSettings build() {
    _p = ref.watch(sharedPrefsProvider);
    return AppSettings(
      uiLang: _p.getString('uiLang') ?? 'en',
      translationLang: _p.getString('translationLang') ?? 'en',
      englishLevel: _p.getString('englishLevel') ?? 'beginner',
      dailyGoalMinutes: _p.getInt('dailyGoal') ?? 15,
      quranFontScale: _p.getDouble('quranFontScale') ?? 1.0,
      onboardingDone: _p.getBool('onboardingDone') ?? false,
    );
  }

  Future<void> save(AppSettings s) async {
    state = s;
    await _p.setString('uiLang', s.uiLang);
    await _p.setString('translationLang', s.translationLang);
    await _p.setString('englishLevel', s.englishLevel);
    await _p.setInt('dailyGoal', s.dailyGoalMinutes);
    await _p.setDouble('quranFontScale', s.quranFontScale);
    await _p.setBool('onboardingDone', s.onboardingDone);
  }
}
