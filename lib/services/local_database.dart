import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/wing_experience.dart';

class LocalDatabase {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'wings_near_me.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE wing_experiences (
            id TEXT PRIMARY KEY,
            firestore_id TEXT,
            user_id TEXT NOT NULL,
            user_name TEXT NOT NULL,
            is_published INTEGER NOT NULL DEFAULT 0,
            restaurant TEXT,
            address TEXT,
            latitude REAL,
            longitude REAL,
            wing_type TEXT,
            wing_style TEXT,
            wing_count INTEGER DEFAULT 0,
            wing_size TEXT,
            sauce_style TEXT,
            sauce_name TEXT,
            spice_level INTEGER DEFAULT 0,
            flavor_tags TEXT,
            overall_rating REAL DEFAULT 0,
            sauce_rating REAL DEFAULT 0,
            crispiness_rating REAL DEFAULT 0,
            meat_quality_rating REAL DEFAULT 0,
            value_rating REAL DEFAULT 0,
            sides TEXT,
            dip_sauce TEXT,
            drink_pairing TEXT,
            price REAL,
            deal_or_special TEXT,
            notes TEXT,
            would_return INTEGER,
            would_recommend INTEGER,
            photo_local_paths TEXT,
            photo_urls TEXT,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            visited_at TEXT,
            published_at TEXT
          )
        ''');
      },
    );
  }

  // --- CRUD ---

  Future<void> saveExperience(WingExperience exp) async {
    final db = await database;
    await db.insert(
      'wing_experiences',
      exp.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateExperience(WingExperience exp) async {
    final db = await database;
    await db.update(
      'wing_experiences',
      exp.toMap(),
      where: 'id = ?',
      whereArgs: [exp.id],
    );
  }

  Future<void> deleteExperience(String id) async {
    final db = await database;
    await db.delete('wing_experiences', where: 'id = ?', whereArgs: [id]);
  }

  Future<WingExperience?> getExperience(String id) async {
    final db = await database;
    final maps = await db.query(
      'wing_experiences',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return WingExperience.fromMap(maps.first);
  }

  /// All experiences for a specific user, newest first
  Future<List<WingExperience>> getUserExperiences(String userId) async {
    final db = await database;
    final maps = await db.query(
      'wing_experiences',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return maps.map((m) => WingExperience.fromMap(m)).toList();
  }

  /// All local experiences, newest first
  Future<List<WingExperience>> getAllExperiences() async {
    final db = await database;
    final maps = await db.query(
      'wing_experiences',
      orderBy: 'created_at DESC',
    );
    return maps.map((m) => WingExperience.fromMap(m)).toList();
  }

  /// Mark an experience as published and store its Firestore ID
  Future<void> markPublished(String localId, String firestoreId) async {
    final db = await database;
    await db.update(
      'wing_experiences',
      {
        'is_published': 1,
        'firestore_id': firestoreId,
        'published_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [localId],
    );
  }

  /// Mark an experience as unpublished
  Future<void> markUnpublished(String localId) async {
    final db = await database;
    await db.update(
      'wing_experiences',
      {
        'is_published': 0,
        'firestore_id': null,
        'published_at': null,
      },
      where: 'id = ?',
      whereArgs: [localId],
    );
  }
}
