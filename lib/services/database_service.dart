import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/phone_number.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'callnova_offline.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE blocked_numbers (
        id TEXT PRIMARY KEY,
        phoneNumber TEXT NOT NULL,
        displayName TEXT,
        category TEXT,
        spamScore INTEGER,
        isSpam INTEGER,
        reportCount INTEGER,
        updatedAt TEXT
      )
    ''');
  }

  Future<void> saveBlockedNumber(PhoneNumber number) async {
    final db = await database;
    await db.insert(
      'blocked_numbers',
      {
        'id': number.id ?? number.phoneNumber,
        'phoneNumber': number.phoneNumber,
        'displayName': number.displayName,
        'category': number.category,
        'spamScore': number.spamScore,
        'isSpam': number.isSpam ? 1 : 0,
        'reportCount': number.reportCount,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> syncBlockedNumbers(List<PhoneNumber> numbers) async {
    final db = await database;
    await db.transaction((txn) async {
      // Clear old cached data for clean sync or keep it based on policy
      // For MVP, we refresh the list
      await txn.delete('blocked_numbers');
      for (var number in numbers) {
        await txn.insert(
          'blocked_numbers',
          {
            'id': number.id ?? number.phoneNumber,
            'phoneNumber': number.phoneNumber,
            'displayName': number.displayName,
            'category': number.category,
            'spamScore': number.spamScore,
            'isSpam': number.isSpam ? 1 : 0,
            'reportCount': number.reportCount,
            'updatedAt': DateTime.now().toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<List<PhoneNumber>> getOfflineBlockedNumbers() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('blocked_numbers');

    return List.generate(maps.length, (i) {
      return PhoneNumber(
        id: maps[i]['id'],
        phoneNumber: maps[i]['phoneNumber'],
        displayName: maps[i]['displayName'] ?? 'Unknown',
        category: maps[i]['category'] ?? 'General',
        spamScore: maps[i]['spamScore'] ?? 0,
        isSpam: maps[i]['isSpam'] == 1,
        reportCount: maps[i]['reportCount'] ?? 0,
        updatedAt: maps[i]['updatedAt'] != null ? DateTime.parse(maps[i]['updatedAt']) : null,
      );
    });
  }

  Future<bool> isNumberBlockedLocally(String phoneNumber) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'blocked_numbers',
      where: 'phoneNumber = ? AND isSpam = 1',
      whereArgs: [phoneNumber],
    );
    return maps.isNotEmpty;
  }
}
