import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../data/contact.dart';
import '../data/contact_group.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('rolodex.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute(''' 
      CREATE TABLE contacts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        firstName TEXT NOT NULL,
        middleName TEXT,
        lastName TEXT NOT NULL,
        suffix TEXT,
        phone TEXT,
        email TEXT
      )
      ''');
    await db.execute('''
      CREATE TABLE group_members (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        group_id INTEGER NOT NULL,
        contact_id INTEGER NOT NULL,
        UNIQUE(group_id, contact_id)
      )
    ''');
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS group_members (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          group_id INTEGER NOT NULL,
          contact_id INTEGER NOT NULL,
          UNIQUE(group_id, contact_id)
        )
      ''');
    }
  }

  Future<Map<int, List<int>>> getGroupMemberships() async {
    final db = await database;
    final rows = await db.query('group_members');
    final Map<int, List<int>> memberships = {};
    for (var row in rows) {
      final gid = row['group_id'] as int;
      final cid = row['contact_id'] as int;
      memberships.putIfAbsent(gid, () => []).add(cid);
    }
    return memberships;
  }

  Future<int> updateContact(Contact contact) async {
    final db = await database;
    final result = await db.update(
      'contacts',
      contact.toMap(),
      where: 'id = ?',
      whereArgs: [contact.id],
    );
    print('DB: Updated contact ${contact.id}, rows affected: $result');
    return result;
  }

  Future<int> insertContact(Contact contact) async {
    final db = await database;
    final map = contact.toMap();
    if (map['id'] == 0) {
      map.remove('id');
    }
    final id = await db.insert('contacts', map);
    print('DB: Inserted contact with new id: $id');
    return id;
  }

  Future<void> seedDatabase(
    List<Contact> initialContacts,
    List<ContactGroup> initialGroups,
  ) async {
    final db = await database;

    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM contacts'),
    );

    print('Database check: $count contacts found.');

    if (count == 0) {
      print('Seeding database with ${initialContacts.length} contacts...');
      for (final contact in initialContacts) {
        final map = contact.toMap();
        map.remove('id'); // let SQLite generate IDs
        await db.insert('contacts', map);
      }
    }

    final memberCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM group_members'),
    );

    if (memberCount == 0) {
      print('Seeding group memberships...');
      for (final group in initialGroups) {
        if (group.id == 0) continue; // Skip "All contacts" virtual group
        for (final contact in group.contacts) {
          // Find the contact index in initialContacts to get its DB ID
          // (assuming they were inserted in order and IDs are 1-based)
          final index = initialContacts.indexOf(contact);
          if (index != -1) {
            final dbContactId = index + 1;
            await db.insert('group_members', {
              'group_id': group.id,
              'contact_id': dbContactId,
            });
          }
        }
      }
      print('Seeding memberships complete.');
    }
  }

  Future<void> insertGroupMembership(int groupId, int contactId) async {
    final db = await database;
    await db.insert('group_members', {
      'group_id': groupId,
      'contact_id': contactId,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<Contact>> getAllContacts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('contacts');
    return maps.map((map) => Contact.fromMap(map)).toList();
  }
}
