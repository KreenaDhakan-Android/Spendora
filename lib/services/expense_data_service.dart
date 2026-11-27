import 'package:spendora/services/notification_data_service.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:spendora/models/expense_model.dart';

class ExpenseDataService extends ChangeNotifier {
  ExpenseDataService._();

  static final ExpenseDataService instance = ExpenseDataService._();

  final List<Expense> _expenses = [];

  List<Expense> get expenses => List.unmodifiable(_expenses);

  bool _isLoaded = false;
  String? _loadedUserId;
  Future<void>? _loadingFuture;

  CollectionReference<Map<String, dynamic>> get _expenseCollection {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('expenses');
  }

  // Load expenses from Firestore.
  Future<void> loadExpenses() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    if (_isLoaded && _loadedUserId == user.uid) {
      return;
    }

    if (_loadingFuture != null) {
      await _loadingFuture;

      if (_isLoaded && _loadedUserId == user.uid) {
        return;
      }
    }

    _loadingFuture = _fetchExpenses(user.uid);

    try {
      await _loadingFuture;
    } finally {
      _loadingFuture = null;
    }
  }

  Future<void> _fetchExpenses(String userId) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('expenses')
          .orderBy('date', descending: true)
          .get();

      if (FirebaseAuth.instance.currentUser?.uid != userId) {
        return;
      }

      _expenses.clear();

      for (final document in snapshot.docs) {
        final expense = Expense.fromMap(document.data());
        _expenses.add(expense);
      }

      _isLoaded = true;
      _loadedUserId = userId;

      notifyListeners();
    } catch (e) {
      debugPrint('Error loading expenses: $e');
      rethrow;
    }
  }

  // Add expense to Firestore and local list.
  Future<void> addExpense(Expense expense) async {
    try {
      await _expenseCollection
          .doc(expense.id.toString())
          .set(expense.toMap());

      _expenses.removeWhere((e) => e.id == expense.id);
      _expenses.insert(0, expense);
      notifyListeners();

      // Create notifications only after the expense is saved.
      await NotificationDataService.instance.createExpenseAdded(expense);

      // Check whether the monthly budget threshold has been reached.
      await NotificationDataService.instance
          .checkBudgetThresholds(expense.date);
    } catch (e) {
      debugPrint('Error adding expense: $e');
      rethrow;
    }
  }

  // Update existing expense in Firestore and local list.
  Future<void> updateExpense(Expense expense) async {
    try {
      await _expenseCollection
          .doc(expense.id.toString())
          .set(expense.toMap());

      final index = _expenses.indexWhere(
            (e) => e.id == expense.id,
      );

      if (index != -1) {
        _expenses[index] = expense;

        // Keep expenses ordered by date.
        _expenses.sort(
              (a, b) => b.date.compareTo(a.date),
        );
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error updating expense: $e');
      rethrow;
    }
  }

  // Delete expense from Firestore and local list.
  Future<Expense?> removeAt(int index) async {
    if (index < 0 || index >= _expenses.length) {
      return null;
    }

    final removed = _expenses.removeAt(index);
    notifyListeners();

    try {
      await _expenseCollection
          .doc(removed.id.toString())
          .delete();

      return removed;
    } catch (e) {
      final safeIndex = index.clamp(0, _expenses.length).toInt();

      _expenses.insert(safeIndex, removed);
      notifyListeners();

      debugPrint('Error deleting expense: $e');
      rethrow;
    }
  }

  // Restore deleted expense in Firestore and local list.
  Future<void> insertAt(int index, Expense expense) async {
    try {
      await _expenseCollection
          .doc(expense.id.toString())
          .set(expense.toMap());

      _expenses.removeWhere((e) => e.id == expense.id);

      final safeIndex = index.clamp(0, _expenses.length).toInt();

      _expenses.insert(safeIndex, expense);

      notifyListeners();
    } catch (e) {
      debugPrint('Error restoring expense: $e');
      rethrow;
    }
  }
}
