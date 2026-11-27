
import 'dart:math' as math;
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:csv/csv.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/expense_model.dart';
import '../../services/expense_data_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/bottom_nav.dart';

// Data calculated from actual expenses for one selected period.
class _PeriodData {
  final List<String> labels;
  final List<double> values;
  final double maxY;
  final List<double> categories;
  final double avgDaily;
  final double change;

  const _PeriodData({
    required this.labels,
    required this.values,
    required this.maxY,
    required this.categories,
    required this.avgDaily,
    required this.change,
  });
}

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int selectedIndex = 1;
  int _period = 0;

  bool _isLoading = true;
  String? _loadError;

  static const List<String> _tabs = [
    'This Month',
    'Last Month',
    'This Year',
  ];

  static const List<String> _categoryNames = [
    'Food',
    'Shopping',
    'Travel',
    'Others',
  ];

  List<Color> get _categoryColors => const [
    AppColors.foodColor,
    AppColors.shoppingColor,
    AppColors.travelColor,
    AppColors.otherColor,
  ];

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  // Load expenses from Firestore using Provider.
  Future<void> _loadExpenses() async {
    try {
      await context.read<ExpenseDataService>().loadExpenses();

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _loadError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _loadError = 'Unable to load your expense data.';
      });
    }
  }

  // ---------------------------------------------------------------------------
  // Date helper
  // ---------------------------------------------------------------------------

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  // ---------------------------------------------------------------------------
  // Get expenses for the currently selected period
  // ---------------------------------------------------------------------------

  List<Expense> _getSelectedPeriodExpenses() {
    final now = DateTime.now();

    final expenses = context.read<ExpenseDataService>().expenses;

    if (_period == 0) {
      final start = DateTime(now.year, now.month, 1);
      final end = DateTime(now.year, now.month, now.day + 1);

      return _filterExpenses(expenses, start, end);
    }

    if (_period == 1) {
      final start = DateTime(now.year, now.month - 1, 1);
      final end = DateTime(now.year, now.month, 1);

      return _filterExpenses(expenses, start, end);
    }

    final start = DateTime(now.year, 1, 1);
    final end = DateTime(now.year, now.month, now.day + 1);

    return _filterExpenses(expenses, start, end);
  }

  // ---------------------------------------------------------------------------
  // Calculate analytics from actual expenses
  // ---------------------------------------------------------------------------

  _PeriodData _calculatePeriodData() {
    final now = DateTime.now();

    final expenses = context.read<ExpenseDataService>().expenses;

    final currentMonthStart = DateTime(now.year, now.month, 1);

    final previousMonthStart =
    DateTime(now.year, now.month - 1, 1);

    final dayAfterToday =
    DateTime(now.year, now.month, now.day + 1);

    if (_period == 0) {
      // This Month
      final currentExpenses = _filterExpenses(
        expenses,
        currentMonthStart,
        dayAfterToday,
      );

      final previousMonthDays =
          DateTime(now.year, now.month, 0).day;

      final comparisonDays =
      math.min(now.day, previousMonthDays);

      final previousMonthComparisonEnd =
      previousMonthStart.add(Duration(days: comparisonDays));

      final previousMonthExpenses = _filterExpenses(
        expenses,
        previousMonthStart,
        previousMonthComparisonEnd,
      );

      final currentTotal = _total(currentExpenses);
      final previousTotal = _total(previousMonthExpenses);

      return _buildMonthlyData(
        currentExpenses,
        currentTotal,
        _percentageChange(currentTotal, previousTotal),
        now.day,
      );
    }

    if (_period == 1) {
      // Last Month
      final previousMonthOfLastMonth =
      DateTime(previousMonthStart.year, previousMonthStart.month - 1, 1);

      final currentExpenses = _filterExpenses(
        expenses,
        previousMonthStart,
        currentMonthStart,
      );

      final previousExpenses = _filterExpenses(
        expenses,
        previousMonthOfLastMonth,
        previousMonthStart,
      );

      final currentTotal = _total(currentExpenses);
      final previousTotal = _total(previousExpenses);

      final daysInPreviousMonth =
          DateTime(now.year, now.month, 0).day;

      return _buildMonthlyData(
        currentExpenses,
        currentTotal,
        _percentageChange(currentTotal, previousTotal),
        daysInPreviousMonth,
      );
    }

    // This Year
    final currentYearStart = DateTime(now.year, 1, 1);

    final currentYearExpenses = _filterExpenses(
      expenses,
      currentYearStart,
      dayAfterToday,
    );

    final previousYearStart = DateTime(now.year - 1, 1, 1);

    final elapsedDays =
        dayAfterToday.difference(currentYearStart).inDays;

    final previousYearComparisonEnd =
    previousYearStart.add(Duration(days: elapsedDays));

    final previousYearExpenses = _filterExpenses(
      expenses,
      previousYearStart,
      previousYearComparisonEnd,
    );

    final currentTotal = _total(currentYearExpenses);
    final previousTotal = _total(previousYearExpenses);

    return _buildYearlyData(
      currentYearExpenses,
      currentTotal,
      _percentageChange(currentTotal, previousTotal),
      elapsedDays,
    );
  }

  // Get expenses within a date range.
  // The start date is included and the end date is excluded.
  List<Expense> _filterExpenses(
      List<Expense> expenses,
      DateTime start,
      DateTime end,
      ) {
    final startDate = _dateOnly(start);
    final endDate = _dateOnly(end);

    return expenses.where((expense) {
      final expenseDate = _dateOnly(expense.date);

      return !expenseDate.isBefore(startDate) &&
          expenseDate.isBefore(endDate);
    }).toList();
  }

  double _total(List<Expense> expenses) {
    return expenses.fold<double>(
      0,
          (sum, expense) => sum + expense.amount.toDouble(),
    );
  }

  // Calculate percentage change without dividing by zero.
  double _percentageChange(double current, double previous) {
    if (previous == 0) {
      return current == 0 ? 0 : 100;
    }

    return ((current - previous) / previous) * 100;
  }

  // ---------------------------------------------------------------------------
  // Monthly analytics
  // ---------------------------------------------------------------------------

  _PeriodData _buildMonthlyData(
      List<Expense> expenses,
      double total,
      double change,
      int elapsedDays,
      ) {
    final weeklyValues = List<double>.filled(5, 0);

    for (final expense in expenses) {
      final weekIndex = (expense.date.day - 1) ~/ 7;

      if (weekIndex >= 0 && weekIndex < weeklyValues.length) {
        weeklyValues[weekIndex] += expense.amount.toDouble();
      }
    }

    final categories = _calculateCategories(expenses);

    final avgDaily = elapsedDays == 0 ? 0.0 : total / elapsedDays;

    return _PeriodData(
      labels: const [
        'Week 1',
        'Week 2',
        'Week 3',
        'Week 4',
        'Week 5',
      ],
      values: weeklyValues,
      maxY: _calculateMaxY(weeklyValues),
      categories: categories,
      avgDaily: avgDaily,
      change: change,
    );
  }

  // ---------------------------------------------------------------------------
  // Yearly analytics
  // ---------------------------------------------------------------------------

  _PeriodData _buildYearlyData(
      List<Expense> expenses,
      double total,
      double change,
      int elapsedDays,
      ) {
    final monthlyValues = List<double>.filled(12, 0);

    for (final expense in expenses) {
      final monthIndex = expense.date.month - 1;

      if (monthIndex >= 0 && monthIndex < monthlyValues.length) {
        monthlyValues[monthIndex] += expense.amount.toDouble();
      }
    }

    final categories = _calculateCategories(expenses);

    final avgDaily = elapsedDays == 0 ? 0.0 : total / elapsedDays;

    return _PeriodData(
      labels: const [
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
      ],
      values: monthlyValues,
      maxY: _calculateMaxY(monthlyValues),
      categories: categories,
      avgDaily: avgDaily,
      change: change,
    );
  }

  // ---------------------------------------------------------------------------
  // Category calculations
  // ---------------------------------------------------------------------------

  List<double> _calculateCategories(List<Expense> expenses) {
    double food = 0;
    double shopping = 0;
    double travel = 0;
    double others = 0;

    for (final expense in expenses) {
      final category = expense.category.trim().toLowerCase();
      final amount = expense.amount.toDouble();

      if (category == 'food') {
        food += amount;
      } else if (category == 'shopping') {
        shopping += amount;
      } else if (category == 'travel') {
        travel += amount;
      } else {
        others += amount;
      }
    }

    return [
      food,
      shopping,
      travel,
      others,
    ];
  }

  // Set a suitable chart height based on the highest value.
  double _calculateMaxY(List<double> values) {
    final highest = values.isEmpty ? 0.0 : values.reduce(math.max);

    if (highest <= 0) return 1000;

    return math.max(
      1000,
      (highest / 1000).ceil() * 1000,
    ).toDouble();
  }

  // ---------------------------------------------------------------------------
  // Number formatting
  // ---------------------------------------------------------------------------

  // Indian number format: ₹24,750 | ₹2,46,000
  String _inr(num value) {
    final amount = value.toDouble();
    final isNegative = amount < 0;

    final formattedValue = amount.abs().toStringAsFixed(2);
    final parts = formattedValue.split('.');

    final integerPart = parts[0];
    final decimalPart = parts[1];

    String formattedInteger;

    if (integerPart.length <= 3) {
      formattedInteger = integerPart;
    } else {
      final lastThree = integerPart.substring(integerPart.length - 3);
      final remaining = integerPart.substring(0, integerPart.length - 3);

      final buffer = StringBuffer();

      for (int i = 0; i < remaining.length; i++) {
        if (i > 0 && (remaining.length - i) % 2 == 0) {
          buffer.write(',');
        }

        buffer.write(remaining[i]);
      }

      formattedInteger = '${buffer.toString()},$lastThree';
    }

    final formattedAmount = decimalPart == '00'
        ? formattedInteger
        : '$formattedInteger.$decimalPart';

    return '${isNegative ? '-' : ''}₹$formattedAmount';
  }

  String _k(num value) {
    if (value == 0) return '0';

    if (value % 1000 == 0) {
      return '${(value / 1000).round()}k';
    }

    return '${(value / 1000).toStringAsFixed(1)}k';
  }

  // ---------------------------------------------------------------------------
  // Export helpers
  // ---------------------------------------------------------------------------

  String _getReportPeriod() {
    final now = DateTime.now();

    if (_period == 0) {
      return '${_tabs[_period]} - ${_monthName(now.month)} ${now.year}';
    }

    if (_period == 1) {
      final previousMonth = DateTime(now.year, now.month - 1, 1);

      return '${_tabs[_period]} - ${_monthName(previousMonth.month)} ${previousMonth.year}';
    }

    return '${_tabs[_period]} - ${now.year}';
  }

  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return months[month - 1];
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  String _fileName(String extension) {
    final period = _tabs[_period].toLowerCase().replaceAll(' ', '_');

    return 'spendora_${period}_${DateTime.now().millisecondsSinceEpoch}.$extension';
  }

  void _showExportMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.deepPurple,
        ),
      );
  }

  // ---------------------------------------------------------------------------
  // Export bottom sheet
  // ---------------------------------------------------------------------------

  void _showExportOptions() {
    if (_isLoading || _loadError != null) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        final width = MediaQuery.of(sheetContext).size.width;

        return Container(
          padding: EdgeInsets.fromLTRB(
            width * 0.06,
            12,
            width * 0.06,
            MediaQuery.of(sheetContext).padding.bottom + 20,
          ),
          decoration: const BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  height: 5,
                  width: 42,
                  decoration: BoxDecoration(
                    color: AppColors.cardBorder,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 22),

              Row(
                children: [
                  Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.darkPurple,
                          AppColors.deepPurple,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.ios_share_rounded,
                      color: AppColors.white,
                      size: 23,
                    ),
                  ),

                  const SizedBox(width: 13),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Export Analytics',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _getReportPeriod(),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),

                  IconButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              const Text(
                'Choose export format',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryText,
                ),
              ),

              const SizedBox(height: 13),

              // PDF option
              _buildExportOption(
                icon: Icons.picture_as_pdf_rounded,
                title: 'Export as PDF',
                subtitle: 'Analytics summary and expense details',
                color: AppColors.deepPurple,
                onTap: () {
                  Navigator.pop(sheetContext);
                  _exportPdf();
                },
              ),

              const SizedBox(height: 12),

              // CSV option
              _buildExportOption(
                icon: Icons.table_chart_rounded,
                title: 'Export as CSV',
                subtitle: 'Expense records for Excel and spreadsheets',
                color: AppColors.incomeGreen,
                onTap: () {
                  Navigator.pop(sheetContext);
                  _exportCsv();
                },
              ),

              const SizedBox(height: 15),

              Center(
                child: Text(
                  'Your report will contain data from the selected period.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.secondaryText.withOpacity(0.9),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildExportOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 15,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: AppColors.cardBorder,
            ),
          ),
          child: Row(
            children: [
              Container(
                height: 45,
                width: 45,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 23,
                ),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: AppColors.secondaryText,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Export PDF
  // ---------------------------------------------------------------------------

  Future<void> _exportPdf() async {
    try {
      final expenses = _getSelectedPeriodExpenses();
      final data = _calculatePeriodData();

      final total = _total(expenses);

      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),

          header: (context) {
            return pw.Container(
              padding: const pw.EdgeInsets.only(bottom: 12),
              decoration: const pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(
                    color: PdfColors.deepPurple,
                    width: 2,
                  ),
                ),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'SPENDORA',
                    style: pw.TextStyle(
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.deepPurple,
                    ),
                  ),
                  pw.Text(
                    'EXPENSE REPORT',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.grey700,
                    ),
                  ),
                ],
              ),
            );
          },

          footer: (context) {
            return pw.Container(
              alignment: pw.Alignment.centerRight,
              margin: const pw.EdgeInsets.only(top: 15),
              child: pw.Text(
                'Page ${context.pageNumber} of ${context.pagesCount}',
                style: const pw.TextStyle(
                  fontSize: 9,
                  color: PdfColors.grey600,
                ),
              ),
            );
          },

          build: (context) {
            final List<List<String>> categoryRows = [];

            for (int i = 0; i < _categoryNames.length; i++) {
              final amount = data.categories[i];

              if (amount <= 0) continue;

              final percentage = total == 0
                  ? 0
                  : (amount / total) * 100;

              categoryRows.add([
                _categoryNames[i],
                'INR ${_inr(amount).replaceAll('₹', '')}',
                '${percentage.toStringAsFixed(1)}%',
              ]);
            }

            return [
              pw.SizedBox(height: 20),

              pw.Text(
                'Analytics Report',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.deepPurple,
                ),
              ),

              pw.SizedBox(height: 6),

              pw.Text(
                _getReportPeriod(),
                style: const pw.TextStyle(
                  fontSize: 12,
                  color: PdfColors.grey700,
                ),
              ),

              pw.SizedBox(height: 6),

              pw.Text(
                'Generated on ${_formatDate(DateTime.now())}',
                style: const pw.TextStyle(
                  fontSize: 9,
                  color: PdfColors.grey600,
                ),
              ),

              pw.SizedBox(height: 22),

              // Summary
              pw.Text(
                'Spending Summary',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),

              pw.SizedBox(height: 12),

              pw.Container(
                padding: const pw.EdgeInsets.all(15),
                decoration: pw.BoxDecoration(
                  color: PdfColors.deepPurple50,
                  borderRadius: pw.BorderRadius.circular(10),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _pdfSummaryRow(
                      'Total Expenses',
                      'INR ${_inr(total).replaceAll('₹', '')}',
                    ),
                    pw.SizedBox(height: 10),
                    _pdfSummaryRow(
                      'Average Daily Spend',
                      'INR ${_inr(data.avgDaily).replaceAll('₹', '')}',
                    ),
                    pw.SizedBox(height: 10),
                    _pdfSummaryRow(
                      'Spending Change',
                      '${data.change >= 0 ? '+' : ''}${data.change.toStringAsFixed(1)}%',
                    ),
                    pw.SizedBox(height: 10),
                    _pdfSummaryRow(
                      'Total Transactions',
                      '${expenses.length}',
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 22),

              // Category breakdown
              pw.Text(
                'Category Breakdown',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),

              pw.SizedBox(height: 10),

              if (categoryRows.isEmpty)
                pw.Text(
                  'No category expenses available.',
                  style: const pw.TextStyle(fontSize: 10),
                )
              else
                pw.TableHelper.fromTextArray(
                  headers: [
                    'Category',
                    'Amount',
                    'Percentage',
                  ],
                  data: categoryRows,
                  headerDecoration: const pw.BoxDecoration(
                    color: PdfColors.deepPurple,
                  ),
                  headerStyle: pw.TextStyle(
                    color: PdfColors.white,
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 10,
                  ),
                  cellStyle: const pw.TextStyle(
                    fontSize: 9,
                  ),
                  cellPadding: const pw.EdgeInsets.all(8),
                  border: pw.TableBorder.all(
                    color: PdfColors.grey300,
                  ),
                ),

              pw.SizedBox(height: 22),

              // Spending trend
              pw.Text(
                'Spending Trend',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),

              pw.SizedBox(height: 10),

              pw.TableHelper.fromTextArray(
                headers: [
                  'Period',
                  'Amount',
                ],
                data: List.generate(
                  data.labels.length,
                      (index) => [
                    data.labels[index],
                    'INR ${_inr(data.values[index]).replaceAll('₹', '')}',
                  ],
                ),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.deepPurple,
                ),
                headerStyle: pw.TextStyle(
                  color: PdfColors.white,
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 10,
                ),
                cellStyle: const pw.TextStyle(
                  fontSize: 9,
                ),
                cellPadding: const pw.EdgeInsets.all(8),
                border: pw.TableBorder.all(
                  color: PdfColors.grey300,
                ),
              ),

              pw.SizedBox(height: 22),

              // Expense details
              pw.Text(
                'Expense Details',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),

              pw.SizedBox(height: 10),

              if (expenses.isEmpty)
                pw.Text(
                  'No expenses recorded for this period.',
                  style: const pw.TextStyle(fontSize: 10),
                )
              else
                pw.TableHelper.fromTextArray(
                  headers: [
                    'Date',
                    'Title',
                    'Category',
                    'Amount',
                  ],
                  data: expenses.map((expense) {
                    return [
                      _formatDate(expense.date),
                      expense.title,
                      expense.category,
                      'INR ${_inr(expense.amount).replaceAll('₹', '')}',
                    ];
                  }).toList(),
                  headerDecoration: const pw.BoxDecoration(
                    color: PdfColors.deepPurple,
                  ),
                  headerStyle: pw.TextStyle(
                    color: PdfColors.white,
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 9,
                  ),
                  cellStyle: const pw.TextStyle(
                    fontSize: 8,
                  ),
                  cellPadding: const pw.EdgeInsets.all(6),
                  border: pw.TableBorder.all(
                    color: PdfColors.grey300,
                  ),
                  columnWidths: {
                    0: const pw.FlexColumnWidth(1.3),
                    1: const pw.FlexColumnWidth(2),
                    2: const pw.FlexColumnWidth(1.3),
                    3: const pw.FlexColumnWidth(1.5),
                  },
                ),

              pw.SizedBox(height: 20),

              pw.Center(
                child: pw.Text(
                  'Generated by Spendora',
                  style: const pw.TextStyle(
                    fontSize: 9,
                    color: PdfColors.grey600,
                  ),
                ),
              ),
            ];
          },
        ),
      );

      final bytes = await pdf.save();

      await Printing.sharePdf(
        bytes: bytes,
        filename: _fileName('pdf'),
      );
    } catch (e, stackTrace) {
      _showExportMessage('PDF Error: $e');

      debugPrint('PDF Export Error: $e');
      debugPrint('PDF Export StackTrace: $stackTrace');
    }
  }

  pw.Widget _pdfSummaryRow(String title, String value) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          title,
          style: const pw.TextStyle(
            fontSize: 10,
            color: PdfColors.grey800,
          ),
        ),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 10,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.deepPurple,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Export CSV
  // ---------------------------------------------------------------------------

  Future<void> _exportCsv() async {
    try {
      final expenses = _getSelectedPeriodExpenses();
      final data = _calculatePeriodData();

      final total = _total(expenses);

      final List<List<dynamic>> rows = [
        ['Spendora Analytics Report'],
        ['Period', _getReportPeriod()],
        ['Generated On', _formatDate(DateTime.now())],
        [],
        ['ANALYTICS SUMMARY'],
        ['Total Expenses', total],
        ['Average Daily Spend', data.avgDaily],
        ['Spending Change (%)', data.change],
        ['Total Transactions', expenses.length],
        [],
        ['CATEGORY BREAKDOWN'],
        ['Category', 'Amount', 'Percentage'],
      ];

      for (int i = 0; i < _categoryNames.length; i++) {
        final amount = data.categories[i];

        if (amount <= 0) continue;

        final percentage =
        total == 0 ? 0.0 : (amount / total) * 100;

        rows.add([
          _categoryNames[i],
          amount,
          '${percentage.toStringAsFixed(1)}%',
        ]);
      }

      rows.addAll([
        [],
        ['SPENDING TREND'],
        ['Period', 'Amount'],
      ]);

      for (int i = 0; i < data.labels.length; i++) {
        rows.add([
          data.labels[i],
          data.values[i],
        ]);
      }

      rows.addAll([
        [],
        ['EXPENSE DETAILS'],
        [
          'ID',
          'Date',
          'Title',
          'Category',
          'Amount',
          'Notes',
        ],
      ]);

      for (final expense in expenses) {
        rows.add([
          expense.id,
          _formatDate(expense.date),
          expense.title,
          expense.category,
          expense.amount,
          expense.notes,
        ]);
      }

      final csvData = const ListToCsvConverter().convert(rows);

      final csvBytes = Uint8List.fromList(
        utf8.encode('\uFEFF$csvData'),
      );

      final file = XFile.fromData(
        csvBytes,
        name: _fileName('csv'),
        mimeType: 'text/csv',
      );

      await SharePlus.instance.share(
        ShareParams(
          files: [file],
          text: 'Spendora ${_getReportPeriod()} Analytics Report',
        ),
      );
    } catch (e) {
      _showExportMessage('Unable to export CSV. Please try again.');
      debugPrint('CSV Export Error: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Main UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    // Listen to Provider so AnalyticsScreen rebuilds whenever expenses change.
    context.watch<ExpenseDataService>();

    final screenSize = MediaQuery.of(context).size;
    final width = screenSize.width;

    final data = _calculatePeriodData();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildHeader(context, width, screenSize.height),

              if (_isLoading)
                SizedBox(
                  height: screenSize.height * 0.45,
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.deepPurple,
                    ),
                  ),
                )
              else if (_loadError != null)
                SizedBox(
                  height: screenSize.height * 0.45,
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.08,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.cloud_off_rounded,
                            size: 45,
                            color: AppColors.secondaryText,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _loadError!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: width * 0.038,
                              color: AppColors.secondaryText,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _isLoading = true;
                                _loadError = null;
                              });

                              _loadExpenses();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.deepPurple,
                              foregroundColor: AppColors.white,
                            ),
                            child: const Text('Try Again'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: width * 0.05,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: screenSize.height * 0.025),

                      // Spending trend
                      _fadeSlide(
                        index: 0,
                        child: _sectionTitle('Spending Trend', width),
                      ),
                      SizedBox(height: screenSize.height * 0.012),
                      _fadeSlide(
                        index: 1,
                        child: _buildBarChartCard(width, data),
                      ),

                      SizedBox(height: screenSize.height * 0.025),

                      // Category breakdown
                      _fadeSlide(
                        index: 2,
                        child: _sectionTitle('Category Breakdown', width),
                      ),
                      SizedBox(height: screenSize.height * 0.012),
                      _fadeSlide(
                        index: 3,
                        child: _buildCategoryCard(
                          width,
                          screenSize.height,
                          data,
                        ),
                      ),

                      SizedBox(height: screenSize.height * 0.02),

                      // Average daily spend
                      _fadeSlide(
                        index: 4,
                        child: _buildAverageCard(
                          width,
                          screenSize.height,
                          data,
                        ),
                      ),

                      SizedBox(height: screenSize.height * 0.025),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),

      // Bottom Navigation
      bottomNavigationBar: BottomNav(
        selectedIndex: selectedIndex,
        onItemTapped: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Header + period tabs
  // ---------------------------------------------------------------------------

  Widget _buildHeader(BuildContext context, double width, double height) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.darkPurple,
            AppColors.deepPurple,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepPurple.withOpacity(0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -40,
              top: -35,
              child: Container(
                height: 150,
                width: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.white.withOpacity(0.07),
                ),
              ),
            ),
            Positioned(
              left: -30,
              bottom: 20,
              child: Container(
                height: 90,
                width: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.white.withOpacity(0.05),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                width * 0.06,
                MediaQuery.of(context).padding.top + height * 0.025,
                width * 0.06,
                height * 0.025,
              ),
              child: Column(
                children: [
                  // Title row
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Analytics',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: (width * 0.052).clamp(18.0, 23.0),
                            fontWeight: FontWeight.bold,
                            color: AppColors.whiteText,
                          ),
                        ),
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 40,
                          minHeight: 40,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.white.withOpacity(0.15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _showExportOptions,
                        icon: const Icon(
                          Icons.ios_share_rounded,
                          color: AppColors.white,
                          size: 22,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: height * 0.02),

                  // Period tabs
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: List.generate(_tabs.length, (i) {
                        final bool active = i == _period;

                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _period = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeOut,
                              padding: const EdgeInsets.symmetric(
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                gradient: active
                                    ? const LinearGradient(
                                  colors: [
                                    AppColors.darkPurple,
                                    AppColors.deepPurple,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                                    : null,
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: active
                                    ? [
                                  BoxShadow(
                                    color: AppColors.deepPurple
                                        .withOpacity(0.30),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ]
                                    : null,
                              ),
                              child: Center(
                                child: Text(
                                  _tabs[i],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize:
                                    (width * 0.033).clamp(11.0, 14.0),
                                    fontWeight: active
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                    color: active
                                        ? AppColors.white
                                        : AppColors.secondaryText,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Bar chart
  // ---------------------------------------------------------------------------

  Widget _buildBarChartCard(double width, _PeriodData data) {
    const double chartH = 150;

    final double maxValue =
    data.values.isEmpty ? 0 : data.values.reduce(math.max);

    final List<double> ticks = List.generate(
      4,
          (i) => (data.maxY / 3) * i,
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        width * 0.035,
        width * 0.05,
        width * 0.035,
        width * 0.035,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepPurple.withOpacity(0.10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Y axis labels
          SizedBox(
            width: 34,
            height: chartH + 14,
            child: Stack(
              children: ticks.map((t) {
                final double y = chartH - (t / data.maxY) * chartH;

                return Positioned(
                  top: y - 7,
                  right: 6,
                  child: Text(
                    _k(t),
                    style: TextStyle(
                      fontSize: width * 0.028,
                      color: AppColors.secondaryText,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Grid + bars + labels
          Expanded(
            child: Column(
              children: [
                SizedBox(
                  height: chartH,
                  child: Stack(
                    children: [
                      // Grid lines
                      ...ticks.map((t) {
                        final double y =
                            chartH - (t / data.maxY) * chartH;

                        return Positioned(
                          top: y,
                          left: 0,
                          right: 0,
                          child: Container(
                            height: 1,
                            color: AppColors.cardBorder.withOpacity(0.8),
                          ),
                        );
                      }),

                      // Bars
                      Row(
                        children: List.generate(data.values.length, (i) {
                          final double v = data.values[i];
                          final bool isMax =
                              v == maxValue && maxValue > 0;

                          final double targetH =
                              (v / data.maxY) * chartH;

                          return Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: FractionallySizedBox(
                                widthFactor: 0.5,
                                child: TweenAnimationBuilder<double>(
                                  key: ValueKey('bar_${_period}_$i'),
                                  tween: Tween<double>(
                                    begin: 0,
                                    end: 1,
                                  ),
                                  duration: Duration(
                                    milliseconds: 600 + (i * 120),
                                  ),
                                  curve: Curves.easeOutCubic,
                                  builder: (context, value, _) {
                                    final double barH = targetH * value;

                                    return SizedBox(
                                      height: chartH,
                                      child: Stack(
                                        alignment: Alignment.bottomCenter,
                                        clipBehavior: Clip.none,
                                        children: [
                                          // Bar
                                          Container(
                                            height: barH,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: isMax
                                                    ? const [
                                                  AppColors.deepPurple,
                                                  AppColors.darkPurple,
                                                ]
                                                    : [
                                                  AppColors.deepPurple
                                                      .withOpacity(0.55),
                                                  AppColors.deepPurple
                                                      .withOpacity(0.30),
                                                ],
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                              ),
                                              borderRadius:
                                              const BorderRadius.only(
                                                topLeft: Radius.circular(8),
                                                topRight: Radius.circular(8),
                                              ),
                                            ),
                                          ),

                                          // Amount label above the tallest bar
                                          if (isMax)
                                            Positioned(
                                              bottom: barH + 4,
                                              left: -8,
                                              right: -8,
                                              child: Opacity(
                                                opacity:
                                                value.clamp(0.0, 1.0),
                                                child: FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Text(
                                                    _inr(v),
                                                    style: TextStyle(
                                                      fontSize: width * 0.026,
                                                      fontWeight:
                                                      FontWeight.bold,
                                                      color:
                                                      AppColors.deepPurple,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: data.labels.map((label) {
                    return Expanded(
                      child: Center(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: width * 0.028,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Category donut + legend
  // ---------------------------------------------------------------------------

  Widget _buildCategoryCard(
      double width,
      double height,
      _PeriodData data,
      ) {
    final double total = data.categories.fold<double>(
      0,
          (a, b) => a + b,
    );

    // Only show categories that have actual spending.
    final visibleCategoryIndexes = List.generate(
      _categoryNames.length,
          (index) => index,
    ).where((index) => data.categories[index] > 0).toList();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.035,
        vertical: height * 0.02,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepPurple.withOpacity(0.10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            height: width * 0.37,
            width: width * 0.37,
            child: Stack(
              alignment: Alignment.center,
              children: [
                TweenAnimationBuilder<double>(
                  key: ValueKey('donut_$_period'),
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 1100),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return CustomPaint(
                      size: Size(width * 0.37, width * 0.37),
                      painter: CategoryDonutPainter(
                        values: data.categories,
                        colors: _categoryColors,
                        progress: value,
                      ),
                    );
                  },
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Total',
                      style: TextStyle(
                        fontSize: width * 0.027,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    Text(
                      _inr(total),
                      style: TextStyle(
                        fontSize: width * 0.03,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: width * 0.035),
          Expanded(
            child: visibleCategoryIndexes.isEmpty
                ? Center(
              child: Text(
                'No expenses added yet',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: width * 0.032,
                  color: AppColors.secondaryText,
                ),
              ),
            )
                : Column(
              children: visibleCategoryIndexes.map((i) {
                final int percent =
                ((data.categories[i] / total) * 100).round();

                return _legendItem(
                  _categoryColors[i],
                  _categoryNames[i],
                  '$percent%',
                  context,
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendItem(
      Color color,
      String title,
      String value,
      BuildContext context,
      ) {
    final width = MediaQuery.of(context).size.width;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.022,
        vertical: width * 0.012,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            height: 9,
            width: 9,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.35),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
          SizedBox(width: width * 0.018),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: width * 0.031,
                color: AppColors.primaryText,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: width * 0.029,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Average daily spend
  // ---------------------------------------------------------------------------

  Widget _buildAverageCard(
      double width,
      double height,
      _PeriodData data,
      ) {
    final bool increased = data.change > 0;
    final bool decreased = data.change < 0;

    final Color trendColor = increased
        ? AppColors.expenseRed
        : decreased
        ? AppColors.incomeGreen
        : AppColors.secondaryText;

    final IconData trendIcon = increased
        ? Icons.trending_up_rounded
        : decreased
        ? Icons.trending_down_rounded
        : Icons.trending_flat_rounded;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.04,
        vertical: height * 0.018,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.lightPurple,
            AppColors.lightCardBackground,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.white.withOpacity(0.8),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepPurple.withOpacity(0.10),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: width * 0.12,
            width: width * 0.12,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  AppColors.deepPurple,
                  AppColors.darkPurple,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppColors.deepPurple.withOpacity(0.30),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.insights_rounded,
              color: AppColors.white,
              size: 26,
            ),
          ),
          SizedBox(width: width * 0.035),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Average Daily Spend',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: width * 0.032,
                    color: AppColors.secondaryText,
                  ),
                ),
                SizedBox(height: height * 0.004),
                Text(
                  _inr(data.avgDaily),
                  style: TextStyle(
                    fontSize: width * 0.055,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryText,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: trendColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  trendIcon,
                  color: trendColor,
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  '${data.change.abs().round()}%',
                  style: TextStyle(
                    color: trendColor,
                    fontSize: width * 0.032,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Shared helpers
  // ---------------------------------------------------------------------------

  Widget _sectionTitle(String title, double width) {
    return Row(
      children: [
        Container(
          height: 18,
          width: 4,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                AppColors.deepPurple,
                AppColors.darkPurple,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: width * 0.043,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryText,
          ),
        ),
      ],
    );
  }

  // Fade + slide-up entrance animation.
  Widget _fadeSlide({
    required Widget child,
    int index = 0,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 450 + (index * 130)),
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

// -----------------------------------------------------------------------------
// Donut chart for category breakdown
// -----------------------------------------------------------------------------

class CategoryDonutPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;
  final double progress;

  CategoryDonutPainter({
    required this.values,
    required this.colors,
    this.progress = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const fullCircle = 2 * math.pi;
    const gap = 0.035;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.16
      ..strokeCap = StrokeCap.butt;

    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: size.width * 0.34,
    );

    // Background track
    paint.color = AppColors.lightPurple.withOpacity(0.5);
    canvas.drawArc(rect, 0, fullCircle, false, paint);

    final total = values.fold<double>(0, (a, b) => a + b);

    if (total == 0) return;

    double startAngle = -math.pi / 2;

    for (int i = 0; i < values.length; i++) {
      if (values[i] <= 0) continue;

      final fullSweep = (values[i] / total) * fullCircle;
      final sweepAngle = math.max(0.0, fullSweep - gap) * progress;

      paint.color = colors[i];

      canvas.drawArc(
        rect,
        startAngle + (gap / 2),
        sweepAngle,
        false,
        paint,
      );

      startAngle += fullSweep;
    }
  }

  @override
  bool shouldRepaint(covariant CategoryDonutPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.values != values ||
        oldDelegate.colors != colors;
  }
}
