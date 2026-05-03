import 'package:sqflite/sqflite.dart';

class DatabaseMigrations {
  static final Map<int, List<String>> migrations = {
    1: [
      '''
      CREATE TABLE contacts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        firstName TEXT NOT NULL,
        middleName TEXT,
        lastName TEXT NOT NULL,
        suffix TEXT,
        phone TEXT,
        email TEXT
      )
      '''
    ],
    2: [
      '''
      CREATE TABLE IF NOT EXISTS group_members (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        group_id INTEGER NOT NULL,
        contact_id INTEGER NOT NULL,
        UNIQUE(group_id, contact_id)
      )
      '''
    ],
    3: [
      'ALTER TABLE contacts ADD COLUMN avatarUrl TEXT;'
    ],
  };

  static Future<void> applyMigrations(Database db, int startVersion, int endVersion) async {
    for (int i = startVersion; i <= endVersion; i++) {
      final queries = migrations[i];
      if (queries != null) {
        for (final query in queries) {
          await db.execute(query);
        }
      }
    }
  }
}
