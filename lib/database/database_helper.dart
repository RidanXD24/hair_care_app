import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // تصميم Singleton عشان نضمن نسخة واحدة من الداتا بيس شغالة
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('aurah_hair.db');
    return _database!;
  }

  // إنشاء الملف جوا مسار التطبيق
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  // 🏗️ بناء الجداول (Schema)
  Future _createDB(Database db, int version) async {
    // 1. جدول بيانات المستخدم وصحة الدايسون
    await db.execute('''
    CREATE TABLE user_profile (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      hair_type TEXT NOT NULL,
      dyson_device TEXT NOT NULL,
      ritual_depth TEXT NOT NULL,
      airwrap_health REAL NOT NULL,
      airstrait_health REAL NOT NULL,
      streak_days INTEGER NOT NULL
    )
    ''');

    // 2. جدول الخزانة (للمنتجات المملوكة والمفضلة)
    await db.execute('''
    CREATE TABLE cabinet (
      product_id TEXT PRIMARY KEY,
      is_owned INTEGER NOT NULL,
      is_fav INTEGER NOT NULL
    )
    ''');
  }

  // =========================================================
  // دوال التعامل مع الخزانة (Cabinet CRUD Operations)
  // =========================================================
  Future<void> saveCabinet(List<String> ownedIds, List<String> favIds) async {
    final db = await instance.database;
    
    await db.transaction((txn) async {
      await txn.delete('cabinet');
      
      Set<String> allIds = {...ownedIds, ...favIds};
      for (String id in allIds) {
        await txn.insert('cabinet', {
          'product_id': id,
          'is_owned': ownedIds.contains(id) ? 1 : 0, 
          'is_fav': favIds.contains(id) ? 1 : 0,
        });
      }
    });
  }

  Future<Map<String, List<String>>> getCabinet() async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query('cabinet');

    List<String> owned = [];
    List<String> fav = [];

    for (var map in maps) {
      String id = map['product_id'] as String;
      if (map['is_owned'] == 1) owned.add(id);
      if (map['is_fav'] == 1) fav.add(id);
    }

    return {'owned': owned, 'fav': fav};
  }

  // =========================================================
  // دوال بروفايل المستخدم (User Profile CRUD) - اللي كانت ناقصة!
  // =========================================================
  Future<void> saveUserProfile(Map<String, dynamic> userData) async {
    final db = await instance.database;
    
    await db.insert(
      'user_profile',
      {
        'id': 1, // دايماً بنستخدم ID 1 لأنه مستخدم واحد فقط
        'name': userData['name'],
        'hair_type': userData['hair_type'],
        'dyson_device': userData['dyson_device'],
        'ritual_depth': userData['ritual_depth'],
        'airwrap_health': userData['airwrap_health'],
        'airstrait_health': userData['airstrait_health'],
        'streak_days': userData['streak_days'],
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getUserProfile() async {
    final db = await instance.database;
    final maps = await db.query('user_profile', where: 'id = ?', whereArgs: [1]);

    if (maps.isNotEmpty) {
      return maps.first;
    }
    return null; 
  }

  // =========================================================
  // إغلاق قاعدة البيانات
  // =========================================================
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}