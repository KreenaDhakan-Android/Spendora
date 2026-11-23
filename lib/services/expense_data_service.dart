import 'package:flutter/foundation.dart';
import 'package:spendora/models/expense_model.dart';

/// In-memory shared store for expenses while the app is running.
class ExpenseDataService extends ChangeNotifier {
  ExpenseDataService._();

  static final ExpenseDataService instance = ExpenseDataService._();

  final List<Expense> _expenses = [];

  List<Expense> get expenses => List.unmodifiable(_expenses);

  void addExpense(Expense expense) {
    _expenses.insert(0, expense);
    notifyListeners();
  }

  Expense? removeAt(int index) {
    if (index < 0 || index >= _expenses.length) return null;
    final removed = _expenses.removeAt(index);
    notifyListeners();
    return removed;
  }

  void insertAt(int index, Expense expense) {
    final safeIndex = index.clamp(0, _expenses.length).toInt();
    _expenses.insert(safeIndex, expense);
    notifyListeners();
  }
}
