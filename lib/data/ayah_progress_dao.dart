import 'package:sqflite/sqflite.dart';
import '../core/srs.dart';
import 'app_database.dart';

enum MemorizationStatus { notStarted, learning, memorized, needsRevision }

class AyahKey {
  const AyahKey(this.surah, this.ayah);
  final int surah, ayah;
}

class AyahProgressDao {
  AyahProgressDao(this._appDb);
  final AppDatabase _appDb;

  Future<void> _ensure(Database d, int s, int a) => d.insert(
      'ayah_progress', {'surah': s, 'ayah': a},
      conflictAlgorithm: ConflictAlgorithm.ignore);

  /// "Understood" only. Listening never changes memorization status.
  Future<void> markStudied(int s, int a) async {
    final d = await _appDb.db;
    await _ensure(d, s, a);
    await d.update('ayah_progress', {'studied': 1},
        where: 'surah=? AND ayah=?', whereArgs: [s, a]);
  }

  /// Only an explicit user action should call this.
  Future<void> setStatus(int s, int a, MemorizationStatus st) async {
    final d = await _appDb.db;
    await _ensure(d, s, a);
    final values = <String, Object?>{'status': st.name};
    if (st == MemorizationStatus.memorized) {
      values['step'] = 0;
      values['next_review'] = Srs.dueAt(0);
    }
    await d.update('ayah_progress', values,
        where: 'surah=? AND ayah=?', whereArgs: [s, a]);
  }

  Future<MemorizationStatus> status(int s, int a) async {
    final d = await _appDb.db;
    final r = await d.query('ayah_progress',
        columns: ['status'], where: 'surah=? AND ayah=?', whereArgs: [s, a]);
    if (r.isEmpty) return MemorizationStatus.notStarted;
    return MemorizationStatus.values.byName(r.first['status'] as String);
  }

  /// Self-assessment after reciting from memory.
  Future<void> review(int s, int a, Rating r) async {
    final d = await _appDb.db;
    final row = await d.query('ayah_progress',
        columns: ['step'], where: 'surah=? AND ayah=?', whereArgs: [s, a]);
    final step = row.isEmpty ? 0 : row.first['step'] as int;
    final next = Srs.nextStep(step, r);
    await d.update(
        'ayah_progress',
        {
          'step': next,
          'next_review': Srs.dueAt(next),
          'status': (r == Rating.difficult
                  ? MemorizationStatus.needsRevision
                  : MemorizationStatus.memorized)
              .name,
        },
        where: 'surah=? AND ayah=?',
        whereArgs: [s, a]);
  }

  Future<List<AyahKey>> due() async {
    final d = await _appDb.db;
    final rows = await d.query('ayah_progress',
        where: "status IN ('memorized','needsRevision') AND next_review <= ?",
        whereArgs: [DateTime.now().millisecondsSinceEpoch],
        orderBy: 'next_review');
    return rows.map((r) => AyahKey(r['surah'] as int, r['ayah'] as int)).toList();
  }

  Future<({int studied, int memorized})> totals() async {
    final d = await _appDb.db;
    final s = Sqflite.firstIntValue(
            await d.rawQuery('SELECT COUNT(*) FROM ayah_progress WHERE studied=1')) ??
        0;
    final m = Sqflite.firstIntValue(await d.rawQuery(
            "SELECT COUNT(*) FROM ayah_progress WHERE status='memorized'")) ??
        0;
    return (studied: s, memorized: m);
  }
}
