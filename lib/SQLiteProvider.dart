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

  static late Database _database;

  Future<Database> get database async {
    if (_database != null)return database;
      _database = await initDB();
      return _database;
  }

  initDB() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, "ExpenseDB2.db");
    return await openDatabase(
        path,
        version: 1,
        onOpen: (db) {},
        onCreate: (Database db, int version) async {
          await db.execute("""
        CREATE TABLE Expense(
          id INTEGER PRIMARY KEY,
          amount REAL,
          date TEXT,
          category TEXT
        )
      """);
          await db.execute(
              "INSERT INTO Expense (id, amount, date, category) VALUES (?, ?, ?, ?)",
              [1, 1000, '2019-04-01 10:00:00', 'Food']
          );
        }
    );
  }

  Future<List<Expense>> getAllExpenses() async{
    final db = await database;
    List<Map> results = await db.query("Expense",columns: Expense.columns,orderBy: "date DESC");
    List<Expense> expenses = [];
    results.forEach((result){
      Expense expense = Expense.fromMap(result as Map<String,dynamic>);
      expenses.add(expense);
    });
    return expenses;
  }

  Future<double> getTotalExpense() async{
    final db = await database;
    List<Map> list = await db.rawQuery("Select SUM(amount) as amount from Expense");
    return list.isNotEmpty?list[0]["amount"]:Null;
  }

  Future<Expense> insert(Expense expense) async{
    final db = await database;
    var maxIdResult = await db.rawQuery("Select MAX(id)+1 as last_inserted_id from Expense");
    var id = maxIdResult.first["last_inserted_id"]??1;
    var result = await db.rawInsert("Insert into Expense(id,amount,date,category) values(?,?,?,?)",[id,expense.amount,
    expense.date.toString(),expense.category]);
    return Expense(id as int, expense.amount, expense.date, expense.category);
  }

  update(Expense product) async{
    final db = await database;
    var result = await db.update("Expense", product.toMap(),where: "id=?",whereArgs: [product.id]);
    return result;
  }

  delete(int id) async{
    final db = await database;
    db.delete("Expense",where: "id=?",whereArgs: [id]);
  }
}