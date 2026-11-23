import 'package:flutter/material.dart';

// Shared expense model (used by Add Expense, All Expenses and Expense Details).
class Expense {
  final int id;
  final String title;
  final num amount;
  final String category;
  final DateTime date;
  final IconData icon;
  final String notes;
  final String? receiptImage;

  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.icon,
    this.notes = '',
    this.receiptImage,
  });
}
