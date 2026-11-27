
import 'dart:async';
import 'dart:math' as math;

import 'package:spendora/screens/authentication/auth_screen.dart';
import 'package:spendora/screens/help_support_screen/help_support_screen.dart';
import 'package:spendora/services/notification_data_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spendora/models/expense_model.dart';
import 'package:spendora/screens/monthly_report_screen/monthly_report_screen.dart';
import 'package:spendora/services/expense_data_service.dart';
import 'package:spendora/services/avatar_service.dart';
import 'package:spendora/screens/set_budget_screen/set_budget_screen.dart';
import 'package:spendora/screens/splash_screen/splash_screen.dart';
import '../../utils/app_colors.dart';
import '../../widgets/bottom_nav.dart';
import 'package:spendora/screens/settings_screen/settings_screen.dart';
import 'package:spendora/screens/all_expenses_screen/all_expenses_screen.dart';
import 'package:spendora/screens/analytics_screen/analytics_screen.dart';
import 'package:spendora/screens/notifications_screen/notifications_screen.dart';

class ExpenseCategory {
  final String name;
  final double amount;
  final Color color;
  final IconData icon;

  const ExpenseCategory(this.name, this.amount, this.color, this.icon);
}

class DashboardScreen extends StatefulWidget {
  final String userName;

  const DashboardScreen({
    super.key,
    this.userName = 'User',
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int selectedIndex = 0;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  double _monthlyBudget = 0;

  String? _selectedAvatarId;

  final Map<String, String> _avatarImages = {
    'male_01': 'assets/images/avatars/male/male_1.png',
    'male_02': 'assets/images/avatars/male/male_2.png',
    'male_03': 'assets/images/avatars/male/male_3.png',
    'male_04': 'assets/images/avatars/male/male_4.png',
    'female_01': 'assets/images/avatars/female/female_1.png',
    'female_02': 'assets/images/avatars/female/female_2.png',
    'female_03': 'assets/images/avatars/female/female_3.png',
    'female_04': 'assets/images/avatars/female/female_4.png',
  };

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
  _budgetSubscription;

  // Get the actual name from Firebase Authentication.
  String get _displayName {
    final authName = FirebaseAuth.instance.currentUser?.displayName?.trim();

    if (authName != null && authName.isNotEmpty) {
      return authName;
    }

    final passedName = widget.userName.trim();

    if (passedName.isNotEmpty && passedName.toLowerCase() != 'user') {
      return passedName;
    }

    return 'User';
  }

  @override
  void initState() {
    super.initState();

    // Automatically load expenses when Dashboard opens.
    _loadExpenses();

    _listenToMonthlyBudget();

    // Load the avatar selected on the ProfileScreen.
    _loadSelectedAvatar();
  }

  @override
  void dispose() {
    _budgetSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadSelectedAvatar() async {
    try {
      final avatarId = await AvatarService.getSelectedAvatar();

      if (!mounted) return;

      setState(() {
        _selectedAvatarId = avatarId;
      });
    } catch (e) {
      debugPrint('Dashboard avatar loading error: $e');
    }
  }

  // Load expenses from Firestore automatically using Provider.
  Future<void> _loadExpenses() async {
    try {
      await context.read<ExpenseDataService>().loadExpenses();
    } catch (e) {
      debugPrint('Dashboard expense loading error: $e');
    }
  }

  void _listenToMonthlyBudget() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return;
    }

    final now = DateTime.now();
    final monthId = '${now.year}-${now.month.toString().padLeft(2, '0')}';

    _budgetSubscription = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('budgets')
        .doc(monthId)
        .snapshots()
        .listen(
          (snapshot) {
        if (!mounted) return;

        final data = snapshot.data();

        setState(() {
          _monthlyBudget = data == null
              ? 0
              : (data['amount'] as num?)?.toDouble() ?? 0;
        });
      },
      onError: (error) {
        debugPrint('Budget loading error: $error');
      },
    );
  }

  List<Expense> get _monthlyExpenses {
    final now = DateTime.now();

    final expenses = context.read<ExpenseDataService>().expenses;

    return expenses.where((expense) {
      return expense.date.year == now.year &&
          expense.date.month == now.month;
    }).toList();
  }

  double get _total {
    return _monthlyExpenses.fold<double>(
      0,
          (sum, expense) => sum + expense.amount.toDouble(),
    );
  }

  double get _todayAmount {
    final now = DateTime.now();

    return _monthlyExpenses
        .where((expense) =>
    expense.date.year == now.year &&
        expense.date.month == now.month &&
        expense.date.day == now.day)
        .fold<double>(
      0,
          (sum, expense) => sum + expense.amount.toDouble(),
    );
  }

  double get _remainingBudget {
    return _monthlyBudget - _total;
  }

  double get _usedRatio {
    if (_monthlyBudget <= 0) return 0;
    return (_total / _monthlyBudget).clamp(0.0, 1.0);
  }

  List<ExpenseCategory> get _categories {
    final Map<String, double> categoryAmounts = {};

    for (final expense in _monthlyExpenses) {
      final category = _normalizeCategory(expense.category);

      categoryAmounts[category] =
          (categoryAmounts[category] ?? 0) + expense.amount.toDouble();
    }

    final List<ExpenseCategory> categories = [];

    for (final entry in categoryAmounts.entries) {
      final category = entry.key;

      Color color;
      IconData icon;

      switch (category.toLowerCase()) {
        case 'food':
          color = AppColors.foodColor;
          icon = Icons.restaurant_rounded;
          break;

        case 'shopping':
          color = AppColors.shoppingColor;
          icon = Icons.shopping_bag_rounded;
          break;

        case 'travel':
          color = AppColors.travelColor;
          icon = Icons.directions_car_rounded;
          break;

        case 'bills':
          color = AppColors.otherColor;
          icon = Icons.receipt_long_rounded;
          break;

        case 'entertainment':
          color = AppColors.foodColor;
          icon = Icons.movie_rounded;
          break;

        default:
          color = AppColors.otherColor;
          icon = Icons.more_horiz_rounded;
      }

      categories.add(
        ExpenseCategory(
          category,
          entry.value,
          color,
          icon,
        ),
      );
    }

    categories.sort((a, b) => b.amount.compareTo(a.amount));

    return categories;
  }

  String _normalizeCategory(String category) {
    final value = category.trim();

    if (value.isEmpty || value.toLowerCase() == 'other') {
      return 'Others';
    }

    if (value.toLowerCase() == 'others') {
      return 'Others';
    }

    return value[0].toUpperCase() + value.substring(1);
  }

  String _rupee(double v) {
    final s = v.toStringAsFixed(0);
    final withCommas =
    s.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
    return '₹$withCommas';
  }

  void _push(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  void _comingSoon(String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$title screen is coming soon.')),
    );
  }

  // Firebase Logout
  Future<void> _logout() async {
    try {
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const AuthScreen(),
        ),
            (route) => false,
      );
    } catch (e) {
      debugPrint('Logout error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to logout. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen to ExpenseDataService changes through Provider.
    context.watch<ExpenseDataService>();

    final size = MediaQuery.of(context).size;
    final width = size.width;
    final hPad = width * 0.05;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: _buildDrawer(context),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(width),
              SizedBox(height: size.height * 0.025),
              _buildHeroCard(width),
              SizedBox(height: size.height * 0.025),
              _buildQuickActions(width),
              SizedBox(height: size.height * 0.025),
              _buildPeriodTiles(width),
              SizedBox(height: size.height * 0.03),
              _buildOverviewSection(width),
              SizedBox(height: size.height * 0.025),
              _buildBudgetCard(width),
            ],
          ),
        ),
      ),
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
  // TOP BAR
  // ---------------------------------------------------------------------------

  Widget _buildTopBar(double width) {
    return Row(
      children: [
        _squareButton(
          icon: Icons.menu_rounded,
          onTap: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back',
                style: TextStyle(
                  fontSize: (width * 0.032).clamp(12.0, 14.0),
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Hello, $_displayName! 👋',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: (width * 0.055).clamp(19.0, 24.0),
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: AppColors.primaryText,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),

        // Notification bell with live unread indicator.
        StreamBuilder<int>(
          stream: NotificationDataService.instance.watchUnreadCount(),
          builder: (context, snapshot) {
            final unreadCount = snapshot.data ?? 0;

            return Stack(
              clipBehavior: Clip.none,
              children: [
                _squareButton(
                  icon: Icons.notifications_none_rounded,
                  onTap: () => _push(const NotificationsScreen()),
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: 11,
                    top: 11,
                    child: Container(
                      height: 9,
                      width: 9,
                      decoration: BoxDecoration(
                        color: AppColors.expenseRed,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.white,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _squareButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          height: 46,
          width: 46,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder),
            boxShadow: [
              BoxShadow(
                color: AppColors.deepPurple.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, color: AppColors.deepPurple, size: 24),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HERO CARD
  // ---------------------------------------------------------------------------

  Widget _buildHeroCard(double width) {
    final usedRatio = _usedRatio;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.darkPurple,
            AppColors.deepPurple,
            AppColors.primaryPurple,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepPurple.withOpacity(0.32),
            blurRadius: 28,
            spreadRadius: 1,
            offset: const Offset(0, 13),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          children: [
            Positioned(
              right: -65,
              top: -85,
              child: _bubble(230, 0.08),
            ),
            Positioned(
              left: -65,
              bottom: -85,
              child: _bubble(190, 0.07),
            ),
            Positioned(
              right: width * 0.34,
              top: 105,
              child: _bubble(65, 0.05),
            ),
            Positioned(
              right: 25,
              bottom: 100,
              child: _bubble(35, 0.06),
            ),
            Padding(
              padding: EdgeInsets.all(width * 0.06),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        height: 36,
                        width: 36,
                        decoration: BoxDecoration(
                          color: AppColors.white.withOpacity(0.16),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.white.withOpacity(0.16),
                          ),
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet_rounded,
                          color: AppColors.white,
                          size: 19,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Total expenses',
                          style: TextStyle(
                            fontSize: (width * 0.038).clamp(14.0, 16.0),
                            fontWeight: FontWeight.w600,
                            color: AppColors.whiteText.withOpacity(0.85),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.white.withOpacity(0.22),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              size: 12,
                              color: AppColors.white,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'This month',
                              style: TextStyle(
                                fontSize: (width * 0.029).clamp(11.0, 13.0),
                                color: AppColors.whiteText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Your spending so far',
                    style: TextStyle(
                      fontSize: (width * 0.032).clamp(12.0, 14.0),
                      color: AppColors.whiteText.withOpacity(0.72),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: _total),
                          duration: const Duration(milliseconds: 1200),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) {
                            return FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                _rupee(value),
                                style: TextStyle(
                                  fontSize: (width * 0.105).clamp(30.0, 42.0),
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -1.2,
                                  height: 1.15,
                                  color: AppColors.whiteText,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Image.asset(
                        'assets/images/wallet_image.png',
                        height: 66,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 58,
                            width: 58,
                            decoration: BoxDecoration(
                              color: AppColors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet_rounded,
                              color: AppColors.white,
                              size: 29,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.account_balance_wallet_rounded,
                          color: AppColors.white,
                          size: 17,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          _monthlyBudget > 0
                              ? '${(_total / _monthlyBudget * 100).round()}%'
                              : 'No budget',
                          style: TextStyle(
                            color: AppColors.whiteText,
                            fontSize: (width * 0.032).clamp(12.0, 14.0),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'of monthly budget used',
                          style: TextStyle(
                            color: AppColors.whiteText.withOpacity(0.82),
                            fontSize: (width * 0.03).clamp(11.0, 13.0),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 23),
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: AppColors.white.withOpacity(0.11),
                      borderRadius: BorderRadius.circular(19),
                      border: Border.all(
                        color: AppColors.white.withOpacity(0.15),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Monthly budget used',
                                style: TextStyle(
                                  fontSize: (width * 0.031).clamp(11.0, 13.0),
                                  color: AppColors.whiteText.withOpacity(0.85),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Text(
                              _monthlyBudget > 0
                                  ? '${(_total / _monthlyBudget * 100).round()}%'
                                  : '--',
                              style: TextStyle(
                                fontSize: (width * 0.04).clamp(14.0, 17.0),
                                fontWeight: FontWeight.w800,
                                color: AppColors.whiteText,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: usedRatio),
                            duration: const Duration(milliseconds: 1200),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, _) {
                              return LinearProgressIndicator(
                                value: value,
                                minHeight: 9,
                                backgroundColor:
                                AppColors.white.withOpacity(0.20),
                                valueColor:
                                const AlwaysStoppedAnimation<Color>(
                                  AppColors.white,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 9),
                        Row(
                          children: [
                            Text(
                              'Spent: ${_rupee(_total)}',
                              style: TextStyle(
                                fontSize: (width * 0.028).clamp(10.0, 12.0),
                                color: AppColors.whiteText.withOpacity(0.75),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              'Budget: ${_monthlyBudget > 0 ? _rupee(_monthlyBudget) : 'Not set'}',
                              style: TextStyle(
                                fontSize: (width * 0.028).clamp(10.0, 12.0),
                                color: AppColors.whiteText.withOpacity(0.75),
                              ),
                            ),
                          ],
                        ),
                      ],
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

  Widget _bubble(double s, double opacity) {
    return Container(
      height: s,
      width: s,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.white.withOpacity(opacity),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // QUICK ACTIONS
  // ---------------------------------------------------------------------------

  Widget _buildQuickActions(double width) {
    return Row(
      children: [
        Expanded(
          child: _actionTile(
            width,
            icon: Icons.receipt_long_rounded,
            label: 'Transactions',
            onTap: () => _push(const AllExpensesScreen()),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _actionTile(
            width,
            icon: Icons.insights_rounded,
            label: 'Analytics',
            onTap: () => _push(const AnalyticsScreen()),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _actionTile(
            width,
            icon: Icons.account_balance_wallet_rounded,
            label: 'Budget',
            onTap: () => _push(const SetBudgetScreen()),
          ),
        ),
      ],
    );
  }

  Widget _actionTile(
      double width, {
        required IconData icon,
        required String label,
        required VoidCallback onTap,
      }) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(23),
      child: InkWell(
        borderRadius: BorderRadius.circular(23),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(
            vertical: width * 0.043,
            horizontal: 4,
          ),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(23),
            border: Border.all(color: AppColors.cardBorder),
            boxShadow: [
              BoxShadow(
                color: AppColors.deepPurple.withOpacity(0.09),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.lightPurple,
                      AppColors.lightCardBackground,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(17),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.deepPurple.withOpacity(0.09),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  color: AppColors.deepPurple,
                  size: 24,
                ),
              ),
              const SizedBox(height: 11),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: (width * 0.031).clamp(11.0, 13.0),
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TODAY / THIS MONTH
  // ---------------------------------------------------------------------------

  Widget _buildPeriodTiles(double width) {
    return Row(
      children: [
        Expanded(
          child: _periodTile(
            width,
            icon: Icons.calendar_today_rounded,
            title: 'Today',
            amount: _rupee(_todayAmount),
            highlighted: false,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _periodTile(
            width,
            icon: Icons.bar_chart_rounded,
            title: 'This Month',
            amount: _rupee(_total),
            highlighted: true,
          ),
        ),
      ],
    );
  }

  Widget _periodTile(
      double width, {
        required IconData icon,
        required String title,
        required String amount,
        required bool highlighted,
      }) {
    return Container(
      padding: EdgeInsets.all(width * 0.042),
      decoration: BoxDecoration(
        color: highlighted ? null : AppColors.white,
        gradient: highlighted
            ? const LinearGradient(
          colors: [
            AppColors.lightPurple,
            AppColors.lightCardBackground,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
            : null,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: highlighted
              ? AppColors.deepPurple.withOpacity(0.24)
              : AppColors.cardBorder,
        ),
        boxShadow: [
          BoxShadow(
            color:
            AppColors.deepPurple.withOpacity(highlighted ? 0.12 : 0.07),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 42,
                width: 42,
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
                      color: AppColors.deepPurple.withOpacity(0.18),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(icon, color: AppColors.white, size: 21),
              ),
              const Spacer(),
              Icon(
                Icons.arrow_outward_rounded,
                color: AppColors.deepPurple.withOpacity(0.65),
                size: 17,
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            title,
            style: TextStyle(
              fontSize: (width * 0.032).clamp(12.0, 14.0),
              color: AppColors.secondaryText,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              style: TextStyle(
                fontSize: (width * 0.052).clamp(18.0, 23.0),
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
                color: AppColors.primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // EXPENSE OVERVIEW
  // ---------------------------------------------------------------------------

  Widget _buildOverviewSection(double width) {
    final chartSize = (width * 0.46).clamp(150.0, 210.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  height: 24,
                  width: 5,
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
                const SizedBox(width: 9),
                Text(
                  'Expense Overview',
                  style: TextStyle(
                    fontSize: (width * 0.048).clamp(16.0, 20.0),
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryText,
                  ),
                ),
              ],
            ),
            TextButton(
              onPressed: () => _push(const AllExpensesScreen()),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: const Size(0, 34),
                foregroundColor: AppColors.deepPurple,
              ),
              child: const Text(
                'View All',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(width * 0.05),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.cardBorder),
            boxShadow: [
              BoxShadow(
                color: AppColors.deepPurple.withOpacity(0.09),
                blurRadius: 20,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Column(
            children: [
              SizedBox(
                height: chartSize,
                width: chartSize,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 1300),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) {
                        return CustomPaint(
                          size: Size(chartSize, chartSize),
                          painter: ExpenseChartPainter(
                            progress: value,
                            categories: _categories,
                          ),
                        );
                      },
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Total spent',
                          style: TextStyle(
                            fontSize: (width * 0.03).clamp(11.0, 13.0),
                            color: AppColors.secondaryText,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _rupee(_total),
                          style: TextStyle(
                            fontSize: (width * 0.05).clamp(17.0, 22.0),
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: _categories.isEmpty
                    ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Column(
                    children: [
                      Icon(
                        Icons.receipt_long_rounded,
                        size: 34,
                        color:
                        AppColors.secondaryText.withOpacity(0.6),
                      ),
                      const SizedBox(height: 9),
                      const Text(
                        'No expenses recorded this month.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )
                    : Column(
                  children: [
                    for (int i = 0; i < _categories.length; i++) ...[
                      _categoryRow(width, _categories[i]),
                      if (i != _categories.length - 1)
                        Padding(
                          padding:
                          const EdgeInsets.symmetric(vertical: 12),
                          child: Divider(
                            height: 1,
                            color:
                            AppColors.cardBorder.withOpacity(0.7),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _categoryRow(double width, ExpenseCategory c) {
    final share = _total > 0 ? c.amount / _total : 0.0;

    return Row(
      children: [
        Container(
          height: 42,
          width: 42,
          decoration: BoxDecoration(
            color: c.color.withOpacity(0.14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(c.icon, color: c.color, size: 21),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      c.name,
                      style: TextStyle(
                        fontSize: (width * 0.036).clamp(13.0, 15.0),
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryText,
                      ),
                    ),
                  ),
                  Text(
                    _rupee(c.amount),
                    style: TextStyle(
                      fontSize: (width * 0.036).clamp(13.0, 15.0),
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: share),
                      duration: const Duration(milliseconds: 1100),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: value,
                            minHeight: 6,
                            backgroundColor: c.color.withOpacity(0.12),
                            valueColor:
                            AlwaysStoppedAnimation<Color>(c.color),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 36,
                    child: Text(
                      '${(share * 100).round()}%',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // BUDGET REMINDER
  // ---------------------------------------------------------------------------

  Widget _buildBudgetCard(double width) {
    final usedRatio = _usedRatio;
    final hasBudget = _monthlyBudget > 0;

    String title;
    String subtitle;

    if (!hasBudget) {
      title = 'Set your monthly budget';
      subtitle = 'Add a budget to track your monthly spending.';
    } else if (_remainingBudget < 0) {
      title = 'Budget exceeded!';
      subtitle =
      'You are ${_rupee(_remainingBudget.abs())} over your monthly budget.';
    } else if (_remainingBudget == 0) {
      title = 'Budget fully used';
      subtitle = 'You have used your entire monthly budget.';
    } else {
      title = 'Budget remaining: ${_rupee(_remainingBudget)}';
      subtitle =
      'You have ${_rupee(_remainingBudget)} left to spend this month.';
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: () => _push(const SetBudgetScreen()),
        child: Ink(
          padding: EdgeInsets.all(width * 0.05),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                AppColors.lightPurple,
                AppColors.lightCardBackground,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: AppColors.white.withOpacity(0.9)),
            boxShadow: [
              BoxShadow(
                color: AppColors.deepPurple.withOpacity(0.11),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              SizedBox(
                height: 62,
                width: 62,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      height: 62,
                      width: 62,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: usedRatio),
                        duration: const Duration(milliseconds: 1200),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) {
                          return CircularProgressIndicator(
                            value: value,
                            strokeWidth: 5,
                            strokeCap: StrokeCap.round,
                            backgroundColor:
                            AppColors.white.withOpacity(0.8),
                            valueColor:
                            const AlwaysStoppedAnimation<Color>(
                              AppColors.deepPurple,
                            ),
                          );
                        },
                      ),
                    ),
                    const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: AppColors.deepPurple,
                      size: 27,
                    ),
                  ],
                ),
              ),
              SizedBox(width: width * 0.04),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: (width * 0.04).clamp(14.0, 17.0),
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: (width * 0.03).clamp(11.0, 13.0),
                        height: 1.4,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    if (hasBudget) ...[
                      const SizedBox(height: 5),
                      Text(
                        'Budget: ${_rupee(_monthlyBudget)}',
                        style: TextStyle(
                          fontSize: (width * 0.03).clamp(11.0, 13.0),
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepPurple,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                height: 36,
                width: 36,
                decoration: BoxDecoration(
                  color: AppColors.white.withOpacity(0.9),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.deepPurple.withOpacity(0.08),
                      blurRadius: 7,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.deepPurple,
                  size: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // DRAWER
  // ---------------------------------------------------------------------------

  Widget _buildDrawerAvatar() {
    final photoUrl = FirebaseAuth.instance.currentUser?.photoURL;

    return Container(
      height: 62,
      width: 62,
      decoration: BoxDecoration(
        color: AppColors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.white.withOpacity(0.4),
          width: 3,
        ),
      ),
      child: ClipOval(
        child: _selectedAvatarId != null &&
            _avatarImages.containsKey(_selectedAvatarId)
            ? Image.asset(
          _avatarImages[_selectedAvatarId]!,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(
              Icons.person_rounded,
              color: AppColors.deepPurple,
              size: 34,
            );
          },
        )
            : photoUrl != null && photoUrl.isNotEmpty
            ? Image.network(
          photoUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(
              Icons.person_rounded,
              color: AppColors.deepPurple,
              size: 34,
            );
          },
        )
            : const Icon(
          Icons.person_rounded,
          color: AppColors.deepPurple,
          size: 34,
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final topInset = MediaQuery.of(context).padding.top;

    return Drawer(
      backgroundColor: AppColors.white,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(22, topInset + 22, 22, 22),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.darkPurple, AppColors.deepPurple],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _buildDrawerAvatar(),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        height: 15,
                        width: 15,
                        decoration: BoxDecoration(
                          color: AppColors.incomeGreen,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.white,
                            width: 2.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: size.width * 0.05,
                          fontWeight: FontWeight.w800,
                          color: AppColors.whiteText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Spend Smarter. Save Better.',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: size.width * 0.032,
                          color: AppColors.whiteText.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
              children: [
                _drawerItem(
                  icon: Icons.dashboard_rounded,
                  title: 'Dashboard',
                  selected: true,
                  onTap: () => Navigator.pop(context),
                ),
                _drawerItem(
                  icon: Icons.receipt_long_rounded,
                  title: 'Transactions',
                  onTap: () {
                    Navigator.pop(context);
                    _push(const AllExpensesScreen());
                  },
                ),
                _drawerItem(
                  icon: Icons.insights_rounded,
                  title: 'Analytics',
                  onTap: () {
                    Navigator.pop(context);
                    _push(const AnalyticsScreen());
                  },
                ),
                _drawerItem(
                  icon: Icons.account_balance_wallet_rounded,
                  title: 'Budget',
                  onTap: () {
                    Navigator.pop(context);
                    _push(const SetBudgetScreen());
                  },
                ),
                _drawerItem(
                  icon: Icons.account_balance_wallet_rounded,
                  title: 'Monthly Report',
                  onTap: () {
                    Navigator.pop(context);
                    _push(const MonthlyReportScreen());
                  },
                ),
                _drawerItem(
                  icon: Icons.settings_rounded,
                  title: 'Settings',
                  onTap: () {
                    Navigator.pop(context);
                    _push(const SettingsScreen());
                  },
                ),
                _drawerItem(
                  icon: Icons.help_outline_rounded,
                  title: 'Help & Support',
                  onTap: () {
                    Navigator.pop(context);
                    _push(const HelpSupportScreen());
                  },
                ),
              ],
            ),
          ),
          const Divider(
            color: AppColors.divider,
            indent: 22,
            endIndent: 22,
            height: 1,
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: _drawerItem(
                icon: Icons.logout_rounded,
                title: 'Logout',
                danger: true,
                onTap: () {
                  Navigator.pop(context);
                  _showLogoutDialog();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool selected = false,
    bool danger = false,
  }) {
    final Color accent = danger ? AppColors.expenseRed : AppColors.deepPurple;
    final Color textColor = danger
        ? AppColors.expenseRed
        : (selected ? AppColors.deepPurple : AppColors.primaryText);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.deepPurple.withOpacity(0.10)
                  : (danger
                  ? AppColors.expenseRed.withOpacity(0.07)
                  : null),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: selected || danger
                      ? accent
                      : AppColors.secondaryText,
                  size: 23,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 15,
                      fontWeight:
                      selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                if (selected)
                  Container(
                    height: 8,
                    width: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.deepPurple,
                      shape: BoxShape.circle,
                    ),
                  )
                else if (!danger)
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.lightText,
                    size: 20,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Logout',
            style: TextStyle(
              color: AppColors.primaryText,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to logout?',
            style: TextStyle(color: AppColors.secondaryText),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.secondaryText),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await _logout();
              },
              child: const Text(
                'Logout',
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
}

// -----------------------------------------------------------------------------
// DONUT CHART
// -----------------------------------------------------------------------------

class ExpenseChartPainter extends CustomPainter {
  final double progress;
  final List<ExpenseCategory> categories;

  ExpenseChartPainter({
    this.progress = 1.0,
    required this.categories,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const fullCircle = 2 * math.pi;
    const gap = 0.06;

    final strokeWidth = size.width * 0.12;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: (size.width - strokeWidth) / 2,
    );

    paint.color = AppColors.lightPurple.withOpacity(0.5);
    canvas.drawArc(rect, 0, fullCircle, false, paint);

    final total = categories.fold<double>(0, (s, c) => s + c.amount);

    if (total <= 0) return;

    double startAngle = -math.pi / 2;

    for (final c in categories) {
      if (c.amount <= 0) continue;

      final fullSweep = (c.amount / total) * fullCircle;
      final sweep = math.max(0.0, fullSweep - gap) * progress;

      paint.color = c.color;
      canvas.drawArc(rect, startAngle + gap / 2, sweep, false, paint);

      startAngle += fullSweep;
    }
  }

  @override
  bool shouldRepaint(covariant ExpenseChartPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.categories != categories;
  }
}
