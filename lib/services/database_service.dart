import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/medicine.dart';
import '../models/reminder.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'medicine_reminder.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE medicines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        dosage TEXT NOT NULL,
        frequency TEXT NOT NULL,
        timing TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        expiryDate INTEGER NOT NULL,
        notes TEXT DEFAULT '',
        reminderEnabled INTEGER DEFAULT 1,
        createdAt INTEGER NOT NULL,
        updatedAt INTEGER NOT NULL,
        userId TEXT NOT NULL,
        firebaseId TEXT DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE reminders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medicineId INTEGER NOT NULL,
        medicineName TEXT NOT NULL,
        hour INTEGER NOT NULL,
        minute INTEGER NOT NULL,
        isEnabled INTEGER DEFAULT 1,
        daysOfWeek TEXT DEFAULT '1,2,3,4,5,6,7',
        createdAt INTEGER NOT NULL,
        userId TEXT NOT NULL,
        firebaseId TEXT DEFAULT ''
      )
    ''');
  }

  // ================= MEDICINE CRUD =================

  Future<int> insertMedicine(Medicine medicine) async {
    final db = await database;
    final map = medicine.toMap();
    map.remove('id');
    return await db.insert('medicines', map);
  }

  Future<List<Medicine>> getMedicines(String userId) async {
    final db = await database;
    final maps = await db.query(
      'medicines',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'createdAt DESC',
    );
    return maps.map((map) => Medicine.fromMap(map)).toList();
  }

  Future<Medicine?> getMedicineById(int id) async {
    final db = await database;
    final maps = await db.query(
      'medicines',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Medicine.fromMap(maps.first);
  }

  Future<int> updateMedicine(Medicine medicine) async {
    final db = await database;
    return await db.update(
      'medicines',
      medicine.toMap(),
      where: 'id = ?',
      whereArgs: [medicine.id],
    );
  }

  Future<int> deleteMedicine(int id) async {
    final db = await database;
    // Also delete associated reminders
    await db.delete('reminders', where: 'medicineId = ?', whereArgs: [id]);
    return await db.delete('medicines', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateMedicineFirebaseId(int localId, String firebaseId) async {
    final db = await database;
    return await db.update(
      'medicines',
      {'firebaseId': firebaseId},
      where: 'id = ?',
      whereArgs: [localId],
    );
  }

  Future<int> updateMedicineQuantity(int id, int newQuantity) async {
    final db = await database;
    return await db.update(
      'medicines',
      {
        'quantity': newQuantity,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Medicine>> getLowStockMedicines(
      String userId, int threshold) async {
    final db = await database;
    final maps = await db.query(
      'medicines',
      where: 'userId = ? AND quantity <= ?',
      whereArgs: [userId, threshold],
    );
    return maps.map((map) => Medicine.fromMap(map)).toList();
  }

  Future<List<Medicine>> searchMedicines(String userId, String query) async {
    final db = await database;
    final maps = await db.query(
      'medicines',
      where: 'userId = ? AND name LIKE ?',
      whereArgs: [userId, '%$query%'],
      orderBy: 'name ASC',
    );
    return maps.map((map) => Medicine.fromMap(map)).toList();
  }

  // ================= REMINDER CRUD =================

  Future<int> insertReminder(Reminder reminder) async {
    final db = await database;
    final map = reminder.toMap();
    map.remove('id');
    return await db.insert('reminders', map);
  }

  Future<List<Reminder>> getReminders(String userId) async {
    final db = await database;
    final maps = await db.query(
      'reminders',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'hour ASC, minute ASC',
    );
    return maps.map((map) => Reminder.fromMap(map)).toList();
  }

  Future<List<Reminder>> getRemindersByMedicineId(int medicineId) async {
    final db = await database;
    final maps = await db.query(
      'reminders',
      where: 'medicineId = ?',
      whereArgs: [medicineId],
      orderBy: 'hour ASC, minute ASC',
    );
    return maps.map((map) => Reminder.fromMap(map)).toList();
  }

  Future<Reminder?> getReminderById(int id) async {
    final db = await database;
    final maps = await db.query(
      'reminders',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Reminder.fromMap(maps.first);
  }

  Future<int> updateReminder(Reminder reminder) async {
    final db = await database;
    return await db.update(
      'reminders',
      reminder.toMap(),
      where: 'id = ?',
      whereArgs: [reminder.id],
    );
  }

  Future<int> deleteReminder(int id) async {
    final db = await database;
    return await db.delete('reminders', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteRemindersByMedicineId(int medicineId) async {
    final db = await database;
    return await db.delete(
      'reminders',
      where: 'medicineId = ?',
      whereArgs: [medicineId],
    );
  }

  Future<int> updateReminderFirebaseId(int localId, String firebaseId) async {
    final db = await database;
    return await db.update(
      'reminders',
      {'firebaseId': firebaseId},
      where: 'id = ?',
      whereArgs: [localId],
    );
  }

  Future<List<Reminder>> getTodayReminders(String userId) async {
    final db = await database;
    final now = DateTime.now();
    // 1=Monday, 7=Sunday in ISO
    final todayDayOfWeek = now.weekday;

    final maps = await db.query(
      'reminders',
      where: 'userId = ? AND isEnabled = 1',
      whereArgs: [userId],
      orderBy: 'hour ASC, minute ASC',
    );

    return maps
        .map((map) => Reminder.fromMap(map))
        .where((r) => r.getDaysList().contains(todayDayOfWeek))
        .toList();
  }

  Future<void> close() async {
    final db = await database;
    db.close();
    _database = null;
  }
}
