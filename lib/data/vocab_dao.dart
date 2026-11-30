import 'package:sqflite/sqflite.dart';
import '../core/srs.dart';
import 'app_database.dart';

class VocabCard {
  VocabCard(this.id, this.word, this.meaningNative, this.surah, this.ayah, this.step);
  final int id, step;
  final String word;
  final String? meaningNative;
  final int? surah, ayah;
  bool get mastered => step >= Srs.masteredFromStep;
}

class VocabDao {
  VocabDao(this._appDb);
  final AppDatabase _appDb;

  VocabCard _map(Map<String, Object?> r) => VocabCard(
      r['id'] as int,
      r['word'] as String,
      r['meaning_native'] as String?,
      r['surah'] as int?,
      r['ayah'] as int?,
      r['step'] as int);

  Future<void> save(String word, {String? meaningNative, int? surah, int? ayah}) async {
    final d = await _appDb.db;
    await d.insert(
        'vocab_cards',
        {
          'word': word,
          'meaning_native': meaningNative,
          'surah': surah,
          'ayah': ayah,
          'next_review': Srs.startOfToday(),
        },
        conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> remove(int id) async {
    final d = await _appDb.db;
    await d.delete('vocab_cards', where: 'id=?', whereArgs: [id]);
  }

  Future<List<VocabCard>> due() async {
    final d = await _appDb.db;
    final rows = await d.query('vocab_cards',
        where: 'next_review <= ?',
        whereArgs: [DateTime.now().millisecondsSinceEpoch],
        orderBy: 'next_review');
    return rows.map(_map).toList();
  }

  Future<List<VocabCard>> all() async {
    final d = await _appDb.db;
    return (await d.query('vocab_cards', orderBy: 'id DESC')).map(_map).toList();
  }

  Future<void> review(VocabCard c, Rating r) async {
    final d = await _appDb.db;
    final next = Srs.nextStep(c.step, r);
    await d.update('vocab_cards', {'step': next, 'next_review': Srs.dueAt(next)},
        where: 'id=?', whereArgs: [c.id]);
  }
}
