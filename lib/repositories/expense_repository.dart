

import '../models/expense.dart';
import '../services/database_helper.dart';
import 'i_mess_repository.dart';

class ExpenseRepository implements IExpenseRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  Future<int> insertExpense(Expense expense) {
    return _dbHelper.insertExpense(expense);
  }

  @override
  Future<List<Expense>> getExpenses() {
    return _dbHelper.getExpenses();
  }

  @override
  Future<int> updateExpense(Expense expense) {
    return _dbHelper.updateExpense(expense);
  }

  @override
  Future<int> deleteExpense(int id) {
    return _dbHelper.deleteExpense(id);
  }
}
