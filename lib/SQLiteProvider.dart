import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'Expense.dart';

class SQLiteProvider {
  SQLiteProvider._();

  static final SQLiteProvider db = SQLiteProvider._();

  static late final Future<Database> _database = initDB();

  Future<Database> get database => _database;


  // Initialize the database
  static Future<Database> initDB() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, "ExpenseDB2.db");
    return await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        // Create the Expense table
        await db.execute("""
          CREATE TABLE Expense(
            id INTEGER PRIMARY KEY,
            amount REAL,
            date TEXT,
            category TEXT
          )
        """);
        // Insert sample data (remove this after testing)
        await db.execute(
            "INSERT INTO Expense (id, amount, date, category) VALUES (?, ?, ?, ?)",
            [1, 1000, '2019-04-01 10:00:00', 'Food']);
      },
    );
  }

  // Get all expenses from the database
  Future<List<Expense>> getAllExpenses() async {
    final db = await database; // Ensures the database is initialized
    List<Map> results = await db.query(
      "Expense",
      columns: Expense.columns,
      orderBy: "date DESC",
    );
    List<Expense> expenses = [];
    results.forEach((result) {
      Expense expense = Expense.fromMap(result as Map<String, dynamic>);
      expenses.add(expense);
    });
    return expenses;
  }

  // Get total expense
  Future<double?> getTotalExpense() async {
    final db = await database; // Ensures the database is initialized
    List<Map> list = await db.rawQuery("SELECT SUM(amount) as amount FROM Expense");
    return list.isNotEmpty ? list[0]["amount"] as double? : null;
  }

  // Insert a new expense
  Future<Expense> insert(Expense expense) async {
    final db = await database; // Ensures the database is initialized
    var maxIdResult = await db.rawQuery("SELECT MAX(id) + 1 as last_inserted_id FROM Expense");
    var id = maxIdResult.first["last_inserted_id"] ?? 1;
    var result = await db.rawInsert(
      "INSERT INTO Expense(id, amount, date, category) VALUES(?, ?, ?, ?)",
      [id, expense.amount, expense.date.toString(), expense.category],
    );
    return Expense(id as int, expense.amount, expense.date, expense.category);
  }

  // Update an expense
  Future<int> update(Expense product) async {
    final db = await database; // Ensures the database is initialized
    var result = await db.update(
      "Expense",
      product.toMap(),
      where: "id = ?",
      whereArgs: [product.id],
    );
    return result;
  }

  // Delete an expense
  Future<int> delete(int id) async {
    final db = await database; // Ensures the database is initialized
    return await db.delete("Expense", where: "id = ?", whereArgs: [id]);
  }
}

