
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:spendora/models/expense_model.dart';
import 'package:spendora/services/notification_preference_service.dart';

class NotificationDataService {
  NotificationDataService._();

  static final NotificationDataService instance =
  NotificationDataService._();

  CollectionReference<Map<String, dynamic>> get _notificationCollection {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('notifications');
  }

  // Listen to all notifications.
  Stream<QuerySnapshot<Map<String, dynamic>>> watchNotifications() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Stream.empty();
    }

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Listen to unread notification count.
  Stream<int> watchUnreadCount() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Stream.value(0);
    }

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('notifications')
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Create an Expense Added notification.
  Future<void> createExpenseAdded(Expense expense) async {
    try {
      final isEnabled =
      await NotificationPreferenceService.instance.isEnabled(
        'expenseAdded',
      );

      if (!isEnabled) return;

      final documentId = 'expense_${expense.id}';
      final notificationRef = _notificationCollection.doc(documentId);

      final existing = await notificationRef.get();

      if (existing.exists) return;

      await notificationRef.set({
        'title': 'Expense Added',
        'message':
        '₹${expense.amount.toStringAsFixed(0)} for ${expense.title}',
        'type': 'expense',
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Expense notification error: $e');
    }
  }

  // Check the current month's spending and create one budget alert.
  Future<void> checkBudgetThresholds(DateTime expenseDate) async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) return;

      final monthId =
          '${expenseDate.year}-${expenseDate.month.toString().padLeft(2, '0')}';

      final budgetSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('budgets')
          .doc(monthId)
          .get();

      if (!budgetSnapshot.exists) return;

      final budget =
          (budgetSnapshot.data()?['amount'] as num?)?.toDouble() ?? 0;

      if (budget <= 0) return;

      final monthStart = DateTime(
        expenseDate.year,
        expenseDate.month,
      );

      final nextMonth = DateTime(
        expenseDate.year,
        expenseDate.month + 1,
      );

      final expensesSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('expenses')
          .where(
        'date',
        isGreaterThanOrEqualTo: Timestamp.fromDate(monthStart),
      )
          .where(
        'date',
        isLessThan: Timestamp.fromDate(nextMonth),
      )
          .get();

      final totalSpent = expensesSnapshot.docs.fold<double>(
        0,
            (sum, document) {
          final amount =
              (document.data()['amount'] as num?)?.toDouble() ?? 0;

          return sum + amount;
        },
      );

      final ratio = totalSpent / budget;

      String? type;
      String? title;
      String? message;

      if (ratio >= 1.0) {
        type = 'budget_exceeded';
        title = 'Budget Exceeded';
        message =
        'You have spent ₹${totalSpent.toStringAsFixed(0)} of your ₹${budget.toStringAsFixed(0)} monthly budget.';
      } else if (ratio >= 0.9) {
        type = 'budget_90';
        title = 'Budget Almost Reached';
        message =
        'You have used ${(ratio * 100).round()}% of your monthly budget.';
      } else if (ratio >= 0.8) {
        type = 'budget_80';
        title = 'Budget Warning';
        message =
        'You have used ${(ratio * 100).round()}% of your monthly budget.';
      }

      if (type == null || title == null || message == null) return;

      // Check the corresponding notification preference.
      final preferenceKey = type == 'budget_exceeded'
          ? 'budgetExceeded'
          : 'budgetLimitAlert';

      final isEnabled =
      await NotificationPreferenceService.instance.isEnabled(
        preferenceKey,
      );

      if (!isEnabled) return;

      // One notification per month and threshold.
      // Existing notifications are not recreated or marked unread again.
      final notificationRef =
      _notificationCollection.doc('budget_${monthId}_$type');

      final existing = await notificationRef.get();

      if (existing.exists) return;

      await notificationRef.set({
        'title': title,
        'message': message,
        'type': type,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Budget notification error: $e');
    }
  }

  // Mark one notification as read.
  Future<void> markAsRead(String notificationId) async {
    try {
      await _notificationCollection.doc(notificationId).update({
        'isRead': true,
      });
    } catch (e) {
      debugPrint('Mark notification as read error: $e');
    }
  }

  // Mark all notifications as read.
  Future<void> markAllAsRead() async {
    try {
      final snapshot = await _notificationCollection
          .where('isRead', isEqualTo: false)
          .get();

      if (snapshot.docs.isEmpty) return;

      final batch = FirebaseFirestore.instance.batch();

      for (final document in snapshot.docs) {
        batch.update(document.reference, {'isRead': true});
      }

      await batch.commit();
    } catch (e) {
      debugPrint('Mark all notifications as read error: $e');
    }
  }

  // Delete one notification.
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _notificationCollection.doc(notificationId).delete();
    } catch (e) {
      debugPrint('Delete notification error: $e');
    }
  }
}
