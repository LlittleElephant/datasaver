import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Local-only storage. Nothing leaves the phone.
class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _db;
  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), 'datasaver.db');
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        // One row per data bundle the user bought.
        await db.execute('''
          CREATE TABLE bundles (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            carrier TEXT NOT NULL,
            sim_slot INTEGER NOT NULL DEFAULT 0,
            total_bytes INTEGER NOT NULL,
            start_at INTEGER NOT NULL,
            expiry_at INTEGER,
            source TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'active',
            raw_sms TEXT
          )
        ''');
        // Per-app limit set by the user (applies to each bundle).
        await db.execute('''
          CREATE TABLE app_limits (
            package_name TEXT PRIMARY KEY,
            limit_bytes INTEGER NOT NULL,
            warn_percent INTEGER NOT NULL DEFAULT 80
          )
        ''');
        // Per-bundle, per-app enforcement state.
        await db.execute('''
          CREATE TABLE bundle_app_state (
            bundle_id INTEGER NOT NULL,
            package_name TEXT NOT NULL,
            warned INTEGER NOT NULL DEFAULT 0,
            locked INTEGER NOT NULL DEFAULT 0,
            extra_granted INTEGER NOT NULL DEFAULT 0,
            PRIMARY KEY (bundle_id, package_name),
            FOREIGN KEY (bundle_id) REFERENCES bundles(id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  Future<int> insertBundle(Map<String, Object?> values) async =>
      (await db).insert('bundles', values);

  Future<List<Map<String, Object?>>> activeBundles() async => (await db)
      .query('bundles', where: "status = 'active'", orderBy: 'start_at DESC');

  Future<void> setLimit(String packageName, int limitBytes,
          {int warnPercent = 80}) async =>
      (await db).insert(
        'app_limits',
        {
          'package_name': packageName,
          'limit_bytes': limitBytes,
          'warn_percent': warnPercent,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

  Future<List<Map<String, Object?>>> limits() async =>
      (await db).query('app_limits');
}
