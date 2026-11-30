import 'app_database.dart';

class StudyDaysDao {
  StudyDaysDao(this._appDb);
  final AppDatabase _appDb;

  static String key(DateTime d) => d.toIso8601String().substring(0, 10);

  Future<void> add({int minutes = 0, int ayahs = 0, int words = 0, int recordings = 0}) async {
    final d = await _appDb.db;
    final day = key(DateTime.now());
    await d.rawInsert(
        'INSERT OR IGNORE INTO study_days(day) VALUES(?)', [day]);
    await d.rawUpdate(
        'UPDATE study_days SET minutes=minutes+?, ayahs=ayahs+?, words=words+?, recordings=recordings+? WHERE day=?',
        [minutes, ayahs, words, recordings, day]);
  }

  Future<int> minutesToday() async {
    final d = await _appDb.db;
    final r = await d.query('study_days',
        columns: ['minutes'], where: 'day=?', whereArgs: [key(DateTime.now())]);
    return r.isEmpty ? 0 : r.first['minutes'] as int;
  }

  /// Consecutive days up to today (or yesterday) with any activity.
  Future<int> streak() async {
    final d = await _appDb.db;
    final rows = await d.query('study_days',
        columns: ['day'],
        where: 'minutes>0 OR ayahs>0 OR words>0 OR recordings>0',
        orderBy: 'day DESC');
    final days = rows.map((r) => r['day'] as String).toSet();
    var cursor = DateTime.now();
    if (!days.contains(key(cursor))) cursor = cursor.subtract(const Duration(days: 1));
    var n = 0;
    while (days.contains(key(cursor))) {
      n++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return n;
  }
}
