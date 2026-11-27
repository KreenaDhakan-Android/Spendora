
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:spendora/screens/analytics_screen/analytics_screen.dart';
import 'package:spendora/services/expense_data_service.dart';
import 'package:spendora/utils/app_colors.dart';

class MonthlyReportScreen extends StatefulWidget {
  const MonthlyReportScreen({super.key});

  @override
  State<MonthlyReportScreen> createState() => _MonthlyReportScreenState();
}

class _MonthlyReportScreenState extends State<MonthlyReportScreen> {
  late DateTime _selectedMonth;

  double? _monthlyBudget;
  bool _isLoading = true;
  String? _errorMessage;

  static const List<String> _months = [
    'January', 'February', 'March', 'April',
    'May', 'June', 'July', 'August',
    'September', 'October', 'November', 'December',
  ];

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);

    _loadReportData();
  }

  // Load expenses and selected month's budget
  Future<void> _loadReportData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await context.read<ExpenseDataService>().loadExpenses();
      await _loadMonthlyBudget(_selectedMonth);
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Unable to load report data.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Fetch budget from Firestore using YYYY-MM document ID
  Future<void> _loadMonthlyBudget(DateTime month) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (mounted) {
        setState(() {
          _monthlyBudget = null;
        });
      }
      return;
    }

    final monthId =
        '${month.year}-${month.month.toString().padLeft(2, '0')}';

    final document = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('budgets')
        .doc(monthId)
        .get();

    // Avoid displaying an older month's result after quick navigation.
    if (!mounted ||
        _selectedMonth.year != month.year ||
        _selectedMonth.month != month.month) {
      return;
    }

    setState(() {
      final data = document.data();

      _monthlyBudget = document.exists
          ? (data?['amount'] as num?)?.toDouble()
          : null;
    });
  }

  // Navigate between months
  Future<void> _changeMonth(int difference) async {
    final newMonth = DateTime(
      _selectedMonth.year,
      _selectedMonth.month + difference,
    );

    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);

    // Do not allow navigation into future months.
    if (newMonth.isAfter(currentMonth)) {
      return;
    }

    setState(() {
      _selectedMonth = newMonth;
      _monthlyBudget = null;
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _loadMonthlyBudget(newMonth);
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Unable to load this month\'s budget.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Get expenses belonging to the selected month
  List<dynamic> get _monthlyExpenses {
    return context.read<ExpenseDataService>().expenses.where((expense) {
      return expense.date.year == _selectedMonth.year &&
          expense.date.month == _selectedMonth.month;
    }).toList();
  }

  // Calculate total expenses
  double get _totalExpense {
    return _monthlyExpenses.fold(
      0.0,
          (total, expense) => total + expense.amount.toDouble(),
    );
  }

  double get _remainingBudget {
    if (_monthlyBudget == null) return 0;

    return _monthlyBudget! - _totalExpense;
  }

  double get _budgetUsedPercentage {
    if (_monthlyBudget == null || _monthlyBudget! <= 0) {
      return 0;
    }

    return (_totalExpense / _monthlyBudget!) * 100;
  }

  bool get _isCurrentMonth {
    final now = DateTime.now();

    return _selectedMonth.year == now.year &&
        _selectedMonth.month == now.month;
  }

  String get _monthName {
    return '${_months[_selectedMonth.month - 1]} ${_selectedMonth.year}';
  }

  String _formatAmount(double amount) {
    final absoluteAmount = amount.abs().toStringAsFixed(0);

    return amount < 0
        ? '-₹$absoluteAmount'
        : '₹$absoluteAmount';
  }

  @override
  Widget build(BuildContext context) {
    // Listen to Provider changes and rebuild the report when expenses change.
    context.watch<ExpenseDataService>();

    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth < 360 ? 16.0 : 24.0;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: Transform.translate(
              offset: const Offset(0, -24),
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.white,
                      AppColors.lightCardBackground,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 20,
                      offset: Offset(0, -6),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    28,
                    horizontalPadding,
                    24,
                  ),
                  child: Column(
                    children: [
                      _buildMonthSelector(),
                      const SizedBox(height: 18),
                      if (_isLoading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 70),
                          child: CircularProgressIndicator(
                            color: AppColors.primaryPurple,
                          ),
                        )
                      else if (_errorMessage != null)
                        _buildErrorState()
                      else
                        _buildReportContent(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.darkPurple,
            AppColors.primaryPurple,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -30,
            right: -20,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.white.withOpacity(0.08),
              ),
            ),
          ),
          Positioned(
            bottom: 10,
            left: -30,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.white.withOpacity(0.06),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 8,
              left: 8,
              right: 16,
              bottom: 40,
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.arrow_back,
                    color: AppColors.whiteText,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: 4),
                const Text(
                  'Monthly Report',
                  style: TextStyle(
                    color: AppColors.whiteText,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Month selector with previous and next arrows
  Widget _buildMonthSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.lightPurple,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: () => _changeMonth(-1),
            icon: const Icon(
              Icons.chevron_left_rounded,
              color: AppColors.buttonPrimary,
            ),
            tooltip: 'Previous month',
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.calendar_month_rounded,
                  size: 17,
                  color: AppColors.buttonPrimary,
                ),
                const SizedBox(width: 7),
                Text(
                  _monthName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.buttonPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: _isCurrentMonth
                ? null
                : () => _changeMonth(1),
            icon: Icon(
              Icons.chevron_right_rounded,
              color: _isCurrentMonth
                  ? AppColors.disabledButton
                  : AppColors.buttonPrimary,
            ),
            tooltip: 'Next month',
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }

  Widget _buildReportContent() {
    final hasBudget = _monthlyBudget != null;

    String message;

    if (!hasBudget) {
      message = 'Set a monthly budget to start tracking your spending.';
    } else if (_remainingBudget < 0) {
      message =
      'You have exceeded your monthly budget. Keep an eye on your spending!';
    } else if (_totalExpense == 0) {
      message = 'You have not recorded any expenses this month yet.';
    } else {
      message = 'Great work! You are managing your monthly budget.';
    }

    return Column(
      children: [
        _buildTrophy(),
        const SizedBox(height: 18),
        Text(
          hasBudget
              ? (_remainingBudget < 0
              ? 'Budget Exceeded!'
              : 'Great Job!')
              : 'Monthly Overview',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryText,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.secondaryText,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                title: 'Monthly Budget',
                amount: hasBudget
                    ? _formatAmount(_monthlyBudget!)
                    : 'Not set',
                icon: Icons.account_balance_wallet_rounded,
                color: AppColors.primaryPurple,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _SummaryCard(
                title: 'Total Expense',
                amount: _formatAmount(_totalExpense),
                icon: Icons.arrow_downward_rounded,
                color: AppColors.expenseRed,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                title: hasBudget && _remainingBudget < 0
                    ? 'Over Budget'
                    : 'Remaining Budget',
                amount: hasBudget
                    ? _formatAmount(_remainingBudget.abs())
                    : '—',
                icon: hasBudget && _remainingBudget < 0
                    ? Icons.warning_rounded
                    : Icons.account_balance_wallet_outlined,
                color: hasBudget && _remainingBudget < 0
                    ? AppColors.warningOrange
                    : AppColors.incomeGreen,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _SummaryCard(
                title: 'Budget Used',
                amount: hasBudget
                    ? '${_budgetUsedPercentage.toStringAsFixed(1)}%'
                    : '—',
                icon: Icons.pie_chart_rounded,
                color: AppColors.deepPurple,
              ),
            ),
          ],
        ),
        if (hasBudget) ...[
          const SizedBox(height: 24),
          _buildBudgetProgress(),
        ],
        const SizedBox(height: 28),
        _buildDetailsButton(context),
      ],
    );
  }

  Widget _buildBudgetProgress() {
    final progress = (_budgetUsedPercentage / 100).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Budget Progress',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryText,
                ),
              ),
              Text(
                '${_budgetUsedPercentage.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.buttonPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AppColors.lightPurple,
              valueColor: AlwaysStoppedAnimation<Color>(
                _budgetUsedPercentage > 100
                    ? AppColors.expenseRed
                    : AppColors.primaryPurple,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${_formatAmount(_totalExpense)} spent out of ${_formatAmount(_monthlyBudget!)}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 50),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 48,
            color: AppColors.expenseRed,
          ),
          const SizedBox(height: 12),
          Text(
            _errorMessage ?? 'Something went wrong.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadReportData,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.buttonPrimary,
              foregroundColor: AppColors.whiteText,
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildTrophy() {
    return SizedBox(
      height: 150,
      width: 170,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.lightPurple.withOpacity(0.7),
            ),
          ),
          Image.asset(
            'assets/images/monthly_report.png',
            height: 130,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) =>
            const Icon(
              Icons.emoji_events_rounded,
              size: 90,
              color: AppColors.warningOrange,
            ),
          ),
          const Positioned(
            top: 6,
            left: 26,
            child: Icon(
              Icons.auto_awesome,
              size: 20,
              color: AppColors.warningOrange,
            ),
          ),
          const Positioned(
            top: 22,
            right: 24,
            child: Icon(
              Icons.auto_awesome,
              size: 14,
              color: AppColors.primaryPurple,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.deepPurple,
            AppColors.buttonPrimary,
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AnalyticsScreen(),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.transparent,
          shadowColor: AppColors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: const Text(
          'View Details',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.whiteText,
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String amount;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: color.withOpacity(0.25),
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: color.withOpacity(0.35),
              ),
            ),
            child: Icon(
              icon,
              size: 20,
              color: color,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    amount,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
