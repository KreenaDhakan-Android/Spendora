
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spendora/models/expense_model.dart';
import 'package:spendora/screens/add_expense_screen/add_expense_screen.dart';
import 'package:spendora/services/expense_data_service.dart';

import '../../utils/app_colors.dart';

class ExpenseDetailsScreen extends StatelessWidget {
  final Expense expense;

  const ExpenseDetailsScreen({
    super.key,
    required this.expense,
  });

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  Color get _color {
    switch (expense.category) {
      case 'Food':
        return AppColors.foodColor;
      case 'Shopping':
        return AppColors.shoppingColor;
      case 'Travel':
        return AppColors.travelColor;
      default:
        return AppColors.otherColor;
    }
  }

  // Indian number format
  String _inr(num value) {
    final fixed = value.toStringAsFixed(2);
    final parts = fixed.split('.');

    final integerPart = parts[0];
    final last3 = integerPart.length > 3
        ? integerPart.substring(integerPart.length - 3)
        : integerPart;

    final rest = integerPart.length > 3
        ? integerPart.substring(0, integerPart.length - 3)
        : '';

    final buffer = StringBuffer();

    for (int i = 0; i < rest.length; i++) {
      if (i > 0 && (rest.length - i) % 2 == 0) {
        buffer.write(',');
      }
      buffer.write(rest[i]);
    }

    final formattedInteger =
    rest.isEmpty ? last3 : '${buffer.toString()},$last3';

    final decimalPart = parts[1] == '00' ? '' : '.${parts[1]}';

    return '₹$formattedInteger$decimalPart';
  }

  String _formatDate(DateTime d) {
    return '${d.day} ${_months[d.month - 1]}, ${d.year}';
  }

  Future<void> _editExpense(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddExpenseScreen(expense: expense),
      ),
    );

    if (result != null && context.mounted) {
      Navigator.pop(context, 'updated');
    }
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Delete Expense',
            style: TextStyle(
              color: AppColors.primaryText,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to delete "${expense.title}"?',
            style: const TextStyle(
              color: AppColors.secondaryText,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.secondaryText,
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);

                try {
                  final expenseService =
                  context.read<ExpenseDataService>();

                  final index = expenseService.expenses.indexWhere(
                        (e) => e.id == expense.id,
                  );

                  if (index == -1) {
                    throw Exception('Expense not found.');
                  }

                  await expenseService.removeAt(index);

                  if (!context.mounted) return;

                  Navigator.pop(context, 'deleted');
                } catch (e) {
                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Unable to delete expense. Please try again.'),
                      backgroundColor: AppColors.expenseRed,
                    ),
                  );
                }
              },
              child: const Text(
                'Delete',
                style: TextStyle(
                  color: AppColors.expenseRed,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Receipt Image Section
  Widget _receiptImageSection(double width, double height) {
    final receiptPath = expense.receiptImage;

    if (receiptPath == null || receiptPath.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    final file = File(receiptPath);

    if (!file.existsSync()) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(width * 0.045),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.cardBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 36,
                width: 36,
                decoration: BoxDecoration(
                  color: AppColors.lightPurple,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  size: 19,
                  color: AppColors.deepPurple,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Receipt Image',
                style: TextStyle(
                  fontSize: width * 0.038,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryText,
                ),
              ),
            ],
          ),
          SizedBox(height: height * 0.015),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.file(
              file,
              width: double.infinity,
              height: height * 0.28,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final width = screenSize.width;
    final height = screenSize.height;
    final Color color = _color;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Decorative background shapes
          Positioned(
            top: -60,
            right: -50,
            child: Container(
              height: 200,
              width: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.lightPurple.withOpacity(0.55),
              ),
            ),
          ),
          Positioned(
            bottom: 30,
            left: -40,
            child: Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.lightPurple.withOpacity(0.35),
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: width * 0.05,
              ),
              child: Column(
                children: [
                  SizedBox(height: height * 0.012),

                  // Top Bar
                  _fadeSlide(
                    index: 0,
                    child: Row(
                      children: [
                        _topButton(
                          Icons.arrow_back_rounded,
                              () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            'Expense Details',
                            style: TextStyle(
                              fontSize: (width * 0.048).clamp(17.0, 21.0),
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryText,
                            ),
                          ),
                        ),
                        _topButton(
                          Icons.edit_rounded,
                              () => _editExpense(context),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: height * 0.03),

                  // Expense Summary Card
                  _fadeSlide(
                    index: 1,
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.045,
                        vertical: height * 0.028,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                          color: AppColors.cardBorder,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.shadow,
                            blurRadius: 18,
                            offset: const Offset(0, 7),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Category Icon
                          TweenAnimationBuilder<double>(
                            tween: Tween<double>(
                              begin: 0.6,
                              end: 1,
                            ),
                            duration: const Duration(milliseconds: 650),
                            curve: Curves.easeOutBack,
                            builder: (context, value, child) {
                              return Transform.scale(
                                scale: value,
                                child: child,
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: color.withOpacity(0.12),
                              ),
                              child: Container(
                                height: width * 0.24,
                                width: width * 0.24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.white,
                                      color.withOpacity(0.18),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  border: Border.all(
                                    color: color.withOpacity(0.25),
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: color.withOpacity(0.18),
                                      blurRadius: 18,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  expense.icon,
                                  color: color,
                                  size: width * 0.12,
                                ),
                              ),
                            ),
                          ),

                          SizedBox(height: height * 0.022),

                          // Expense Title
                          Text(
                            expense.title,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: (width * 0.055).clamp(19.0, 25.0),
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryText,
                            ),
                          ),

                          SizedBox(height: height * 0.008),

                          // Amount
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _inr(expense.amount),
                              style: TextStyle(
                                fontSize: (width * 0.09).clamp(29.0, 40.0),
                                fontWeight: FontWeight.bold,
                                color: AppColors.deepPurple,
                              ),
                            ),
                          ),

                          SizedBox(height: height * 0.02),

                          // Date and Category
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 9,
                            runSpacing: 9,
                            children: [
                              _infoChip(
                                icon: Icons.calendar_month_rounded,
                                label: _formatDate(expense.date),
                              ),
                              _categoryChip(color),
                            ],
                          ),

                          SizedBox(height: height * 0.018),

                          Container(
                            height: 1,
                            width: double.infinity,
                            color: AppColors.divider,
                          ),

                          SizedBox(height: height * 0.015),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.incomeGreen,
                                size: 17,
                              ),
                              const SizedBox(width: 7),
                              Text(
                                'Expense recorded',
                                style: TextStyle(
                                  fontSize: width * 0.032,
                                  color: AppColors.secondaryText,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: height * 0.025),

                  // Notes Section
                  _fadeSlide(
                    index: 2,
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(width * 0.045),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.cardBorder,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.shadow,
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                height: 36,
                                width: 36,
                                decoration: BoxDecoration(
                                  color: AppColors.lightPurple,
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: const Icon(
                                  Icons.sticky_note_2_rounded,
                                  size: 19,
                                  color: AppColors.deepPurple,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Notes',
                                style: TextStyle(
                                  fontSize: width * 0.038,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: height * 0.015),
                          Text(
                            expense.notes.trim().isEmpty
                                ? 'No notes added.'
                                : expense.notes,
                            style: TextStyle(
                              fontSize: width * 0.034,
                              height: 1.5,
                              fontStyle: expense.notes.trim().isEmpty
                                  ? FontStyle.italic
                                  : FontStyle.normal,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: height * 0.025),

                  // Receipt Image Section
                  _fadeSlide(
                    index: 3,
                    child: _receiptImageSection(width, height),
                  ),

                  SizedBox(height: height * 0.03),

                  // Edit and Delete Buttons
                  _fadeSlide(
                    index: 4,
                    child: Row(
                      children: [
                        Expanded(
                          child: _actionButton(
                            icon: Icons.edit_rounded,
                            label: 'Edit Expense',
                            color: AppColors.deepPurple,
                            onTap: () => _editExpense(context),
                          ),
                        ),
                        SizedBox(width: width * 0.035),
                        Expanded(
                          child: _actionButton(
                            icon: Icons.delete_outline_rounded,
                            label: 'Delete',
                            color: AppColors.expenseRed,
                            onTap: () => _confirmDelete(context),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: height * 0.035),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Info Chip
  Widget _infoChip({
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.lightCardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.cardBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: AppColors.deepPurple,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
          ),
        ],
      ),
    );
  }

  // Category Chip
  Widget _categoryChip(Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 8,
            width: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            expense.category,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
          ),
        ],
      ),
    );
  }

  // Top Button
  Widget _topButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          height: 42,
          width: 42,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.cardBorder,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(
            icon,
            color: AppColors.deepPurple,
            size: 22,
          ),
        ),
      ),
    );
  }

  // Action Button
  Widget _actionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: color.withOpacity(0.10),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: color.withOpacity(0.20),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: color,
                size: 19,
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Fade and Slide Animation
  Widget _fadeSlide({
    required Widget child,
    int index = 0,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: 0,
        end: 1,
      ),
      duration: Duration(
        milliseconds: 450 + (index * 130),
      ),
      curve: Curves.easeOutCubic,
      builder: (context, value, builtChild) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 24 * (1 - value)),
            child: builtChild,
          ),
        );
      },
      child: child,
    );
  }
}
