import 'dart:convert';
import 'package:flutter/services.dart';

class SurahInfo {
  SurahInfo(this.number, this.nameAr, this.nameEn, this.revelation, this.ayahCount);
  final int number, ayahCount;
  final String nameAr, nameEn, revelation;
}

class AyahText {
  AyahText(this.surah, this.ayah, this.arabic, this.translation);
  final int surah, ayah;
  final String arabic;
  final String? translation;
}

/// Reads bundled, verified data only. Arabic text and translations stay in
/// separate files so they can never be mixed up in the UI.
class QuranRepository {
  Map<String, dynamic>? _quran;
  Map<String, dynamic>? _translation;

  Future<void> _load() async {
    _quran ??= jsonDecode(await rootBundle.loadString('assets/quran/quran.json'))
        as Map<String, dynamic>;
    _translation ??= jsonDecode(
            await rootBundle.loadString('assets/quran/translations/en_sahih.json'))
        as Map<String, dynamic>;
  }

  Future<List<SurahInfo>> surahs() async {
    await _load();
    return [
      for (final s in _quran!['surahs'] as List)
        SurahInfo(s['number'] as int, s['nameAr'] as String, s['nameEn'] as String,
            s['revelation'] as String, (s['ayahs'] as List).length)
    ];
  }

  Future<AyahText?> ayah(int surah, int ayah) async {
    await _load();
    for (final s in _quran!['surahs'] as List) {
      if (s['number'] != surah) continue;
      for (final a in s['ayahs'] as List) {
        if (a['n'] == ayah) {
          return AyahText(surah, ayah, a['ar'] as String,
              _translation!['$surah:$ayah'] as String?);
        }
      }
    }
    return null;
  }
}
