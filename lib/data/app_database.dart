import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Single local SQLite database. No network, no account.
class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();
  Database? _db;

  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'app.db');
    return openDatabase(path, version: 1, onCreate: (d, _) async {
      await d.execute('''
        CREATE TABLE ayah_progress(
          surah INTEGER NOT NULL, ayah INTEGER NOT NULL,
          status TEXT NOT NULL DEFAULT 'notStarted',
          studied INTEGER NOT NULL DEFAULT 0,
          step INTEGER NOT NULL DEFAULT 0,
          next_review INTEGER,
          PRIMARY KEY (surah, ayah))''');
      await d.execute('''
        CREATE TABLE vocab_cards(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          word TEXT NOT NULL, meaning_native TEXT,
          surah INTEGER, ayah INTEGER,
          step INTEGER NOT NULL DEFAULT 0,
          next_review INTEGER NOT NULL,
          UNIQUE(word, surah, ayah))''');
      await d.execute('''
        CREATE TABLE study_days(
          day TEXT PRIMARY KEY,
          minutes INTEGER NOT NULL DEFAULT 0,
          ayahs INTEGER NOT NULL DEFAULT 0,
          words INTEGER NOT NULL DEFAULT 0,
          recordings INTEGER NOT NULL DEFAULT 0)''');
      await d.execute('''
        CREATE TABLE recordings(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          path TEXT NOT NULL, sentence TEXT, created_at INTEGER NOT NULL)''');
      await d.execute('''
        CREATE TABLE notes(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          surah INTEGER, ayah INTEGER, body TEXT NOT NULL, created_at INTEGER NOT NULL)''');
      await d.execute('''
        CREATE TABLE bookmarks(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          kind TEXT NOT NULL, surah INTEGER, ayah INTEGER, word TEXT,
          created_at INTEGER NOT NULL)''');
    });
  }

  /// Deletes all user data on this device.
  Future<void> wipe() async {
    final d = await db;
    for (final t in ['ayah_progress', 'vocab_cards', 'study_days', 'recordings', 'notes', 'bookmarks']) {
      await d.delete(t);
    }
  }
}
