import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/contribution.dart';
import '../models/expense.dart';
import '../models/meal_plan.dart';
import '../models/member.dart';


class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database; // Private database instance

  factory DatabaseHelper() {
    return _instance; // Singleton pattern to ensure only one instance
  }

  DatabaseHelper._internal();

  // Getter for the database instance. Initializes if not already.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Initializes the database
  Future<Database> _initDatabase() async {
    // Get the default databases location.
    String documentsDirectory = await getDatabasesPath();
    String path = join(documentsDirectory, 'mess_management.db'); // Database file name

    // Open the database or create it if it doesn't exist
    return await openDatabase(
      path,
      version: 1, // Database version
      onCreate: _onCreate, // Called when the database is created
      onUpgrade: _onUpgrade, // Called when the database needs to be upgraded
    );
  }

  // Defines the schema and creates tables for the first time
  Future _onCreate(Database db, int version) async {
    // Create Members table
    await db.execute('''
      CREATE TABLE members(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        contact TEXT NOT NULL
      )
    ''');

    // Create Meal Plans table
    await db.execute('''
      CREATE TABLE meal_plans(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        mealType TEXT NOT NULL,
        description TEXT NOT NULL
      )
    ''');

    // Create Expenses table with a foreign key to members
    await db.execute('''
      CREATE TABLE expenses(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        description TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        paidByMemberId INTEGER NOT NULL,
        FOREIGN KEY (paidByMemberId) REFERENCES members (id) ON DELETE CASCADE
      )
    ''');

    // Create Contributions table with a foreign key to members
    await db.execute('''
      CREATE TABLE contributions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        memberId INTEGER NOT NULL,
        amount REAL NOT NULL,
        FOREIGN KEY (memberId) REFERENCES members (id) ON DELETE CASCADE
      )
    ''');
  }

  // Handles database upgrades (e.g., adding new tables or columns)
  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // This is where you would handle schema changes in future versions.
    // For now, we only have version 1, so this method is a placeholder.
    // Example: if (oldVersion < 2) { await db.execute("ALTER TABLE members ADD COLUMN email TEXT"); }
  }

  // --- CRUD Operations for Members ---

  Future<int> insertMember(Member member) async {
    final db = await database;
    return await db.insert('members', member.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Member>> getMembers() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('members');
    return List.generate(maps.length, (i) => Member.fromMap(maps[i]));
  }

  Future<int> updateMember(Member member) async {
    final db = await database;
    return await db.update(
      'members',
      member.toMap(),
      where: 'id = ?',
      whereArgs: [member.id],
    );
  }

  Future<int> deleteMember(int id) async {
    final db = await database;
    return await db.delete(
      'members',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- CRUD Operations for Meal Plans ---

  Future<int> insertMealPlan(MealPlan mealPlan) async {
    final db = await database;
    return await db.insert('meal_plans', mealPlan.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<MealPlan>> getMealPlans() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('meal_plans', orderBy: 'date DESC, mealType ASC');
    return List.generate(maps.length, (i) => MealPlan.fromMap(maps[i]));
  }

  Future<int> updateMealPlan(MealPlan mealPlan) async {
    final db = await database;
    return await db.update(
      'meal_plans',
      mealPlan.toMap(),
      where: 'id = ?',
      whereArgs: [mealPlan.id],
    );
  }

  Future<int> deleteMealPlan(int id) async {
    final db = await database;
    return await db.delete(
      'meal_plans',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- CRUD Operations for Expenses ---

  Future<int> insertExpense(Expense expense) async {
    final db = await database;
    return await db.insert('expenses', expense.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Expense>> getExpenses() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('expenses', orderBy: 'date DESC');
    return List.generate(maps.length, (i) => Expense.fromMap(maps[i]));
  }

  Future<int> updateExpense(Expense expense) async {
    final db = await database;
    return await db.update(
      'expenses',
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  Future<int> deleteExpense(int id) async {
    final db = await database;
    return await db.delete(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- CRUD Operations for Contributions ---

  Future<int> insertContribution(Contribution contribution) async {
    final db = await database;
    return await db.insert('contributions', contribution.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Contribution>> getContributions() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('contributions', orderBy: 'date DESC');
    return List.generate(maps.length, (i) => Contribution.fromMap(maps[i]));
  }

  Future<int> updateContribution(Contribution contribution) async {
    final db = await database;
    return await db.update(
      'contributions',
      contribution.toMap(),
      where: 'id = ?',
      whereArgs: [contribution.id],
    );
  }

  Future<int> deleteContribution(int id) async {
    final db = await database;
    return await db.delete(
      'contributions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
