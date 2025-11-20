import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/survey_model.dart';

class DatabaseService {
  static Database? _database;
  static final DatabaseService instance = DatabaseService._internal();

  DatabaseService._internal();

  factory DatabaseService() {
    return instance;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Platform check for web
    try {
      final String path = join(await getDatabasesPath(), 'survey_database.db');

      return await openDatabase(
        path,
        version: 1,
        onCreate: _createDatabase,
      );
    } catch (e) {
      // Web platform par alternative solution
      print('Database initialization error: $e');
      throw Exception('Database not supported on this platform');
    }
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE survey_data(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        rating REAL NOT NULL,
        serviceType TEXT NOT NULL,
        feedback TEXT,
        timestamp INTEGER NOT NULL
      )
    ''');
  }

  // Insert survey data
  Future<int> insertSurvey(SurveyModel survey) async {
    try {
      final Database db = await database;
      return await db.insert('survey_data', survey.toMap());
    } catch (e) {
      print('Error inserting survey: $e');
      throw Exception('Failed to save data: $e');
    }
  }

  // Get all surveys
  Future<List<SurveyModel>> getAllSurveys() async {
    try {
      final Database db = await database;
      final List<Map<String, dynamic>> maps =
      await db.query('survey_data', orderBy: 'timestamp DESC');

      return List.generate(maps.length, (i) {
        return SurveyModel.fromMap(maps[i]);
      });
    } catch (e) {
      print('Error getting surveys: $e');
      return []; // Return empty list instead of throwing error
    }
  }

  // Get average rating
  Future<double> getAverageRating() async {
    try {
      final Database db = await database;
      final List<Map<String, dynamic>> maps =
      await db.rawQuery('SELECT AVG(rating) as avg FROM survey_data');

      return maps.first['avg'] ?? 0.0;
    } catch (e) {
      print('Error getting average rating: $e');
      return 0.0;
    }
  }

  // Get total responses count
  Future<int> getTotalResponses() async {
    try {
      final Database db = await database;
      return Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM survey_data')
      ) ?? 0;
    } catch (e) {
      print('Error getting total responses: $e');
      return 0;
    }
  }
}