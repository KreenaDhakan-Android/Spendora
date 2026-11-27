
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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

  // Convert Expense object into Firestore data.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category,
      'date': Timestamp.fromDate(date),
      'iconKey': _getIconKey(icon),
      'notes': notes,
      'receiptImage': receiptImage,
    };
  }

  // Convert Firestore data into Expense object.
  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: (map['id'] as num).toInt(),
      title: map['title'] ?? '',
      amount: map['amount'] ?? 0,
      category: map['category'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
      icon: _getIconFromKey(map['iconKey'] ?? 'category'),
      notes: map['notes'] ?? '',
      receiptImage: map['receiptImage'],
    );
  }

  // Convert IconData into a string key.
  static String _getIconKey(IconData icon) {
    if (icon == Icons.restaurant_rounded) return 'restaurant';
    if (icon == Icons.shopping_bag_rounded) return 'shopping';
    if (icon == Icons.flight_rounded) return 'flight';
    if (icon == Icons.receipt_long_rounded) return 'receipt';
    if (icon == Icons.movie_rounded) return 'movie';
    if (icon == Icons.category_rounded) return 'category';
    if (icon == Icons.home_rounded) return 'home';
    if (icon == Icons.medical_services_rounded) return 'health';
    if (icon == Icons.school_rounded) return 'education';
    if (icon == Icons.pets_rounded) return 'pets';
    if (icon == Icons.fitness_center_rounded) return 'fitness';
    if (icon == Icons.card_giftcard_rounded) return 'gift';
    if (icon == Icons.directions_car_rounded) return 'car';
    if (icon == Icons.phone_android_rounded) return 'phone';
    if (icon == Icons.local_cafe_rounded) return 'coffee';
    if (icon == Icons.work_rounded) return 'work';

    return 'category';
  }

  // Convert string key back into IconData.
  static IconData _getIconFromKey(String key) {
    const icons = {
      'restaurant': Icons.restaurant_rounded,
      'shopping': Icons.shopping_bag_rounded,
      'flight': Icons.flight_rounded,
      'receipt': Icons.receipt_long_rounded,
      'movie': Icons.movie_rounded,
      'category': Icons.category_rounded,
      'home': Icons.home_rounded,
      'health': Icons.medical_services_rounded,
      'education': Icons.school_rounded,
      'pets': Icons.pets_rounded,
      'fitness': Icons.fitness_center_rounded,
      'gift': Icons.card_giftcard_rounded,
      'car': Icons.directions_car_rounded,
      'phone': Icons.phone_android_rounded,
      'coffee': Icons.local_cafe_rounded,
      'work': Icons.work_rounded,
    };

    return icons[key] ?? Icons.category_rounded;
  }
}
