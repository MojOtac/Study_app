import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class LocalDatabase extends ChangeNotifier {
  // Singleton pattern
  static final LocalDatabase _instance = LocalDatabase._internal();
  factory LocalDatabase() => _instance;
  LocalDatabase._internal();

  static Database? _database;

  // In-memory cached values with initial defaults matching your DB insert
  int _streak = 0;
  int _focusTime = 25;
  int _breakTime = 5;
  int _sessions = 4;
  int _dailyGoal = 120;
  int _isDarkMode = 0;
  int _completedTime = 0;
  int _completedSession = 0;
  String _lastUpdatedDate = '2025-07-29'; // Day of development :]
  String _lastStreakDate = '2025-07-29';

  // Public getters
  int get streak => _streak;
  int get focusTime => _focusTime;
  int get breakTime => _breakTime;
  int get sessions => _sessions;
  int get dailyGoal => _dailyGoal;
  int get isDarkMode => _isDarkMode;
  int get completedTime => _completedTime;
  int get completedSession => _completedSession;
  String get lastUpdatedDate => _lastUpdatedDate;
  String get lastStreakDate => _lastStreakDate;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    await _loadAllData();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'local_database.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE user (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            streak INTEGER,
            focusTime INTEGER,
            breakTime INTEGER,
            sessions INTEGER,
            dailyGoal INTEGER,
            completedSession INTEGER,
            isDarkMode INTEGER,
            completedTime INTEGER,
            lastUpdatedDate TEXT,
            lastStreakDate TEXT
          )
        ''');

        // Insert initial values in minutes
        await db.rawInsert(
          'INSERT INTO user (streak, focusTime, breakTime, sessions, dailyGoal, completedSession, isDarkMode, completedTime, lastUpdatedDate, lastStreakDate) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
          [0, 25, 5, 4, 120, 0, 0, 0, '2025-07-29', '2025-07-29'],
        );
      },
    );
  }

  // Load all user data into memory
  Future<void> _loadAllData() async {
    final db = await database;
    final List<Map<String, Object?>> result =
        await db.query('user', where: 'id = ?', whereArgs: [1]);

    if (result.isNotEmpty) {
      final row = result.first;
      _streak = row['streak'] as int? ?? 0;
      _focusTime = row['focusTime'] as int? ?? 25;
      _breakTime = row['breakTime'] as int? ?? 5;
      _sessions = row['sessions'] as int? ?? 4;
      _dailyGoal = row['dailyGoal'] as int? ?? 120;
      _isDarkMode = row['isDarkMode'] as int? ?? 0;
      _completedTime = row['completedTime'] as int? ?? 0;
      _completedSession = row['completedSession'] as int? ?? 0;
      _lastUpdatedDate = row['lastUpdatedDate'] as String? ?? '2025-07-29';
      _lastStreakDate = row['lastStreakDate'] as String? ?? '2025-07-29';
      notifyListeners();
    }
  }

  // Generic update method helper
  Future<void> _updateField(String fieldName, var value) async {
    final db = await database;
    await db.rawUpdate(
      'UPDATE user SET $fieldName = ? WHERE id = 1',
      [value],
    );
  }

  // Update methods that update both DB and in-memory cache, then notify listeners

  Future<void> updateLastStreakDate(String datum) async{
    await _updateField('lastStreakDate', datum);
    _lastStreakDate = datum;
    notifyListeners();
  }

  Future<void> updateLastUpdatedDate(String datum) async{
    await _updateField('lastUpdatedDate', datum);
    _lastUpdatedDate = datum;
    notifyListeners();
  }

  Future<void> updateCompletedSession(int num) async{
    await _updateField('completedSession', num);
    _completedSession = num;
    notifyListeners();
  }

  // updateing completed time and checking whether it is enough to update the streak
  Future<void> updateCompletedTime(int min) async{
    await _updateField('completedTime', min);
    _completedTime = min;
    notifyListeners();
    await increaseStreakIFNeeded();
  }

  Future<void> updateFocus(int min) async {
    await _updateField('focusTime', min);
    _focusTime = min;
    notifyListeners();
  }

  Future<void> updateBreak(int min) async {
    await _updateField('breakTime', min);
    _breakTime = min;
    notifyListeners();
  }

  Future<void> updateSessions(int num) async {
    await _updateField('sessions', num);
    _sessions = num;
    notifyListeners();
  }

  Future<void> updateDailyGoal(int min) async {
    await _updateField('dailyGoal', min);
    _dailyGoal = min;
    notifyListeners();
  }

  Future<void> updateDarkMode(int value) async{
    await _updateField('isDarkMode', value);
    _isDarkMode = value;
    notifyListeners();
  }

  // helper function for reseting streak
  Future<void> resetStreak() async {
    await _updateField('streak', 0);
    _streak = 0;
    notifyListeners();
  }

  // helper function for increaseing streak
  Future<void> increaseStreak() async{
    _streak = _streak + 1;
    await _updateField('streak', _streak);
    notifyListeners();
  }

  // function for reseting completed hours
  Future<bool> resetCompletedTimeIfNewDay(bool startOfApp) async{
    final String today = DateTime.now().toIso8601String().split('T')[0];
    if(_lastUpdatedDate!=today)
    {
      if(startOfApp)
      {
        await updateCompletedSession(0);
      }
      await updateCompletedTime(0);
      await updateLastUpdatedDate(today);
      return true;
    }
    return false;
  }

  // function for increaseing streak
  Future<void> increaseStreakIFNeeded() async{
    if(_completedTime >= _dailyGoal)
    {
      final String today = DateTime.now().toIso8601String().split('T')[0];
      
      final DateTime startDate = DateTime.parse(_lastStreakDate);
      final DateTime endDate = DateTime.parse(today);

      if(endDate.difference(startDate).inDays == 1)
      {
        await increaseStreak();
        await updateLastStreakDate(today);
      }
    }
  }

  // function for reseting streak
  Future<void> resetStreakIfNeeded() async{
    final String today = DateTime.now().toIso8601String().split('T')[0];
    
    final DateTime startDate = DateTime.parse(_lastStreakDate);
    final DateTime endDate = DateTime.parse(today);

    if(endDate.difference(startDate).inDays > 1)
    {
      await resetStreak();
    }
  }
}
