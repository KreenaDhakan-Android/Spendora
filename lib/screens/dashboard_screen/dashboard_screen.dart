
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:spendora/screens/set_budget_screen/set_budget_screen.dart';
import '../../utils/app_colors.dart';
import '../../widgets/bottom_nav.dart';
import 'package:spendora/screens/all_expenses_screen/all_expenses_screen.dart';
import 'package:spendora/screens/analytics_screen/analytics_screen.dart';
import 'package:spendora/screens/notifications_screen/notifications_screen.dart';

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

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final width = screenSize.width;

    return Scaffold(
      backgroundColor: AppColors.background,

      // Sidebar
      drawer: Drawer(
        backgroundColor: AppColors.white,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(28),
            bottomRight: Radius.circular(28),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Drawer Header
                Container(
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
                      bottomRight: Radius.circular(32),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.deepPurple.withOpacity(0.25),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomRight: Radius.circular(32),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -30,
                          top: -25,
                          child: Container(
                            height: 120,
                            width: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.white.withOpacity(0.07),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 45,
                          bottom: -40,
                          child: Container(
                            height: 80,
                            width: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.white.withOpacity(0.05),
                            ),
                          ),
                        ),
                        Positioned(
                          left: -25,
                          bottom: 20,
                          child: Container(
                            height: 70,
                            width: 70,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.white.withOpacity(0.04),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            width * 0.06,
                            MediaQuery.of(context).padding.top +
                                screenSize.height * 0.035,
                            width * 0.06,
                            screenSize.height * 0.03,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    height: 74,
                                    width: 74,
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.white.withOpacity(0.75),
                                          AppColors.white.withOpacity(0.20),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.18),
                                          blurRadius: 14,
                                          offset: const Offset(0, 5),
                                        ),
                                      ],
                                    ),
                                    child: Container(
                                      decoration: const BoxDecoration(
                                        color: AppColors.white,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.person_rounded,
                                        color: AppColors.deepPurple,
                                        size: 38,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: 3,
                                    bottom: 3,
                                    child: Container(
                                      height: 16,
                                      width: 16,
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
                              SizedBox(height: screenSize.height * 0.015),
                              Text(
                                widget.userName,
                                style: TextStyle(
                                  fontSize: width * 0.05,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.whiteText,
                                ),
                              ),
                              SizedBox(height: screenSize.height * 0.008),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.white.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: AppColors.white.withOpacity(0.18),
                                  ),
                                ),
                                child: Text(
                                  'Spend Smarter. Save Better.',
                                  style: TextStyle(
                                    fontSize: width * 0.031,
                                    color: AppColors.whiteText.withOpacity(0.9),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: screenSize.height * 0.018),

                _drawerItem(
                  context,
                  index: 0,
                  icon: Icons.dashboard_rounded,
                  title: 'Dashboard',
                  selected: true,
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),

                _drawerItem(
                  context,
                  index: 1,
                  icon: Icons.receipt_long_rounded,
                  title: 'Transactions',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AllExpensesScreen(),
                      ),
                    );
                  },
                ),

                _drawerItem(
                  context,
                  index: 1,
                  icon: Icons.receipt_long_rounded,
                  title: 'Analytics',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AnalyticsScreen(),
                      ),
                    );
                  },
                ),

                _drawerItem(
                  context,
                  index: 3,
                  icon: Icons.account_balance_wallet_rounded,
                  title: 'Budget',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SetBudgetScreen(),
                      ),
                    );
                  },
                ),

                _drawerItem(
                  context,
                  index: 4,
                  icon: Icons.settings_rounded,
                  title: 'Settings',
                ),

                _drawerItem(
                  context,
                  index: 5,
                  icon: Icons.help_outline_rounded,
                  title: 'Help & Support',
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(
                    color: AppColors.divider,
                    indent: 22,
                    endIndent: 22,
                  ),
                ),

                _drawerItem(
                  context,
                  index: 6,
                  icon: Icons.logout_rounded,
                  title: 'Logout',
                  iconColor: AppColors.expenseRed,
                  textColor: AppColors.expenseRed,
                  onTap: () {
                    Navigator.pop(context);

                    showDialog(
                      context: context,
                      builder: (dialogContext) {
                        return AlertDialog(
                          backgroundColor: AppColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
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
                            style: TextStyle(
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
                              onPressed: () {
                                Navigator.pop(dialogContext);

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Logout functionality will be added later.',
                                    ),
                                  ),
                                );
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
                  },
                ),

                SizedBox(height: screenSize.height * 0.02),
              ],
            ),
          ),
        ),
      ),

      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Improved Dashboard Header
              Container(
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
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.deepPurple.withOpacity(0.25),
                      blurRadius: 22,
                      offset: const Offset(0, 9),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                  child: Stack(
                    children: [
                      // Decorative circles
                      Positioned(
                        right: -45,
                        top: -55,
                        child: Container(
                          height: 180,
                          width: 180,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.white.withOpacity(0.07),
                          ),
                        ),
                      ),
                      Positioned(
                        left: -45,
                        top: 105,
                        child: Container(
                          height: 115,
                          width: 115,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.white.withOpacity(0.045),
                          ),
                        ),
                      ),
                      Positioned(
                        right: width * 0.30,
                        bottom: 105,
                        child: Container(
                          height: 65,
                          width: 65,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.white.withOpacity(0.045),
                          ),
                        ),
                      ),
                      Positioned(
                        right: -20,
                        bottom: 20,
                        child: Container(
                          height: 90,
                          width: 90,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.white.withOpacity(0.035),
                          ),
                        ),
                      ),

                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          width * 0.055,
                          MediaQuery.of(context).padding.top +
                              screenSize.height * 0.025,
                          width * 0.055,
                          screenSize.height * 0.028,
                        ),
                        child: Column(
                          children: [
                            // Greeting Row
                            _fadeSlide(
                              index: 0,
                              child: Row(
                                children: [
                                  Builder(
                                    builder: (context) => IconButton(
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                        minWidth: 42,
                                        minHeight: 42,
                                      ),
                                      style: IconButton.styleFrom(
                                        backgroundColor:
                                        AppColors.white.withOpacity(0.14),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                          BorderRadius.circular(15),
                                          side: BorderSide(
                                            color: AppColors.white.withOpacity(
                                              0.16,
                                            ),
                                          ),
                                        ),
                                      ),
                                      onPressed: () {
                                        Scaffold.of(context).openDrawer();
                                      },
                                      icon: const Icon(
                                        Icons.menu_rounded,
                                        color: AppColors.white,
                                        size: 25,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 12),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'WELCOME BACK',
                                          style: TextStyle(
                                            fontSize: width * 0.025,
                                            letterSpacing: 1.5,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.whiteText
                                                .withOpacity(0.68),
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          'Hello, ${widget.userName}! 👋',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: (width * 0.048)
                                                .clamp(17.0, 21.0),
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 0.2,
                                            color: AppColors.whiteText,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          'Track every rupee, save more.',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: (width * 0.030)
                                                .clamp(11.0, 13.0),
                                            color: AppColors.whiteText
                                                .withOpacity(0.78),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(width: 8),

                                  // Notification Icon
                                  IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 42,
                                      minHeight: 42,
                                    ),
                                    style: IconButton.styleFrom(
                                      backgroundColor:
                                      AppColors.white.withOpacity(0.14),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(15),
                                        side: BorderSide(
                                          color: AppColors.white.withOpacity(
                                            0.16,
                                          ),
                                        ),
                                      ),
                                    ),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                          const NotificationsScreen(),
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.notifications_none_rounded,
                                      color: AppColors.white,
                                      size: 25,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: screenSize.height * 0.028),

                            // Total Expenses Card
                            _fadeSlide(
                              index: 1,
                              child: Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(width * 0.045),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: AppColors.white.withOpacity(0.8),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.darkPurple.withOpacity(
                                        0.18,
                                      ),
                                      blurRadius: 22,
                                      offset: const Offset(0, 9),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                height: 7,
                                                width: 7,
                                                decoration: const BoxDecoration(
                                                  color: AppColors.primaryPurple,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 7),
                                              Text(
                                                'Total Expenses',
                                                style: TextStyle(
                                                  fontSize: (width * 0.034)
                                                      .clamp(12.0, 15.0),
                                                  fontWeight: FontWeight.w600,
                                                  color:
                                                  AppColors.secondaryText,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(
                                            height: screenSize.height * 0.010,
                                          ),
                                          FittedBox(
                                            fit: BoxFit.scaleDown,
                                            alignment: Alignment.centerLeft,
                                            child: Text(
                                              '₹24,750',
                                              style: TextStyle(
                                                fontSize: (width * 0.065)
                                                    .clamp(23.0, 29.0),
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: -0.5,
                                                color: AppColors.primaryText,
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            height: screenSize.height * 0.010,
                                          ),
                                          Row(
                                            children: [
                                              Container(
                                                padding:
                                                const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: AppColors.expenseRed
                                                      .withOpacity(0.10),
                                                  borderRadius:
                                                  BorderRadius.circular(20),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                  MainAxisSize.min,
                                                  children: [
                                                    const Icon(
                                                      Icons.trending_up_rounded,
                                                      color:
                                                      AppColors.expenseRed,
                                                      size: 15,
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      '12%',
                                                      style: TextStyle(
                                                        color: AppColors
                                                            .expenseRed,
                                                        fontSize: width * 0.032,
                                                        fontWeight:
                                                        FontWeight.bold,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(width: 7),
                                              Expanded(
                                                child: Text(
                                                  'from last month',
                                                  maxLines: 1,
                                                  overflow:
                                                  TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    color: AppColors
                                                        .secondaryText,
                                                    fontSize: width * 0.028,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Center(
                                        child: Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: RadialGradient(
                                              colors: [
                                                AppColors.lightPurple
                                                    .withOpacity(0.95),
                                                AppColors.lightPurple
                                                    .withOpacity(0.25),
                                              ],
                                            ),
                                          ),
                                          child: Image.asset(
                                            'assets/images/wallet_image.png',
                                            height: screenSize.height * 0.095,
                                            fit: BoxFit.contain,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                              return SizedBox(
                                                height:
                                                screenSize.height * 0.095,
                                                child: const Icon(
                                                  Icons
                                                      .account_balance_wallet_rounded,
                                                  color: AppColors.deepPurple,
                                                  size: 48,
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: width * 0.05),
                child: Column(
                  children: [
                    SizedBox(height: screenSize.height * 0.02),

                    // Today and This Month
                    _fadeSlide(
                      index: 2,
                      child: Row(
                        children: [
                          Expanded(
                            child: _summaryCard(
                              context,
                              icon: Icons.calendar_month_rounded,
                              title: 'Today',
                              amount: '₹850',
                              highlighted: false,
                            ),
                          ),
                          SizedBox(width: width * 0.035),
                          Expanded(
                            child: _summaryCard(
                              context,
                              icon: Icons.bar_chart_rounded,
                              title: 'This Month',
                              amount: '₹24,750',
                              highlighted: true,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: screenSize.height * 0.025),

                    // Expense Overview Heading
                    _fadeSlide(
                      index: 3,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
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
                                'Expense Overview',
                                style: TextStyle(
                                  fontSize: width * 0.043,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AllExpensesScreen(),
                                ),
                              );
                            },
                            child: Row(
                              children: [
                                Text(
                                  'View All',
                                  style: TextStyle(
                                    color: AppColors.deepPurple,
                                    fontSize: width * 0.032,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 3),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: AppColors.deepPurple,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: screenSize.height * 0.008),

                    // Expense Overview Card
                    _fadeSlide(
                      index: 4,
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: width * 0.035,
                          vertical: screenSize.height * 0.02,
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
                                    tween: Tween<double>(begin: 0, end: 1),
                                    duration:
                                    const Duration(milliseconds: 1300),
                                    curve: Curves.easeOutCubic,
                                    builder: (context, value, _) {
                                      return CustomPaint(
                                        size: Size(width * 0.37, width * 0.37),
                                        painter: ExpenseChartPainter(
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
                                        '₹24,750',
                                        style: TextStyle(
                                          fontSize: width * 0.034,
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
                              child: Column(
                                children: [
                                  _legendItem(
                                    AppColors.foodColor,
                                    'Food',
                                    '₹8,500',
                                    context,
                                  ),
                                  _legendItem(
                                    AppColors.shoppingColor,
                                    'Shopping',
                                    '₹6,200',
                                    context,
                                  ),
                                  _legendItem(
                                    AppColors.travelColor,
                                    'Travel',
                                    '₹4,000',
                                    context,
                                  ),
                                  _legendItem(
                                    AppColors.otherColor,
                                    'Others',
                                    '₹6,050',
                                    context,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: screenSize.height * 0.02),

                    // Budget Reminder
                    _fadeSlide(
                      index: 5,
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: width * 0.04,
                          vertical: screenSize.height * 0.018,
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
                                color: AppColors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.warningOrange
                                        .withOpacity(0.30),
                                    blurRadius: 12,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.emoji_events_rounded,
                                color: AppColors.warningOrange,
                                size: 27,
                              ),
                            ),
                            SizedBox(width: width * 0.035),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "You're on track!",
                                    style: TextStyle(
                                      fontSize: width * 0.036,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryText,
                                    ),
                                  ),
                                  SizedBox(
                                    height: screenSize.height * 0.004,
                                  ),
                                  Text(
                                    'Keep going to reach your monthly budget.',
                                    style: TextStyle(
                                      fontSize: width * 0.029,
                                      color: AppColors.secondaryText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              height: 30,
                              width: 30,
                              decoration: BoxDecoration(
                                color: AppColors.white.withOpacity(0.8),
                                shape: BoxShape.circle,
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

  // Fade + slide-up entrance animation
  Widget _fadeSlide({required Widget child, int index = 0}) {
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

  // Drawer Item
  Widget _drawerItem(
      BuildContext context, {
        required IconData icon,
        required String title,
        int index = 0,
        Color? iconColor,
        Color? textColor,
        bool selected = false,
        VoidCallback? onTap,
      }) {
    final bool isDanger = iconColor != null;
    final Color baseColor = iconColor ?? AppColors.deepPurple;

    final item = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap ??
                  () {
                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$title screen is coming soon.'),
                  ),
                );
              },
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              gradient: selected
                  ? LinearGradient(
                colors: [
                  AppColors.deepPurple.withOpacity(0.16),
                  AppColors.deepPurple.withOpacity(0.04),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              )
                  : null,
              color: isDanger ? AppColors.expenseRed.withOpacity(0.07) : null,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected
                    ? AppColors.deepPurple.withOpacity(0.20)
                    : isDanger
                    ? AppColors.expenseRed.withOpacity(0.18)
                    : Colors.transparent,
              ),
            ),
            child: Row(
              children: [
                Container(
                  height: 38,
                  width: 38,
                  decoration: BoxDecoration(
                    gradient: selected
                        ? const LinearGradient(
                      colors: [
                        AppColors.deepPurple,
                        AppColors.darkPurple,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                        : null,
                    color: selected ? null : baseColor.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: selected
                        ? [
                      BoxShadow(
                        color: AppColors.deepPurple.withOpacity(0.30),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                        : null,
                  ),
                  child: Icon(
                    icon,
                    color: selected ? AppColors.white : baseColor,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textColor ??
                          (selected
                              ? AppColors.deepPurple
                              : AppColors.primaryText),
                      fontSize: 15,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                if (!isDanger)
                  Container(
                    height: 24,
                    width: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected
                          ? AppColors.deepPurple.withOpacity(0.12)
                          : AppColors.lightPurple.withOpacity(0.45),
                    ),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: selected
                          ? AppColors.deepPurple
                          : AppColors.lightText,
                      size: 18,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 320 + (index * 60)),
      curve: Curves.easeOutCubic,
      builder: (context, value, builtChild) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(-22 * (1 - value), 0),
            child: builtChild,
          ),
        );
      },
      child: item,
    );
  }

  // Summary Card (Today / This Month)
  Widget _summaryCard(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String amount,
        bool highlighted = false,
      }) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    final Color titleColor = highlighted
        ? AppColors.whiteText.withOpacity(0.85)
        : AppColors.secondaryText;
    final Color amountColor =
    highlighted ? AppColors.whiteText : AppColors.primaryText;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () {},
        child: Ink(
          decoration: BoxDecoration(
            gradient: highlighted
                ? const LinearGradient(
              colors: [
                AppColors.darkPurple,
                AppColors.deepPurple,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
                : LinearGradient(
              colors: [
                AppColors.white,
                AppColors.lightPurple.withOpacity(0.55),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: highlighted
                  ? AppColors.white.withOpacity(0.12)
                  : AppColors.cardBorder,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.deepPurple
                    .withOpacity(highlighted ? 0.28 : 0.10),
                blurRadius: highlighted ? 18 : 14,
                offset: Offset(0, highlighted ? 8 : 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              children: [
                Positioned(
                  right: -22,
                  top: -22,
                  child: Container(
                    height: 80,
                    width: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: highlighted
                          ? AppColors.white.withOpacity(0.10)
                          : AppColors.deepPurple.withOpacity(0.06),
                    ),
                  ),
                ),
                Positioned(
                  right: 18,
                  bottom: -26,
                  child: Container(
                    height: 56,
                    width: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: highlighted
                          ? AppColors.white.withOpacity(0.06)
                          : AppColors.deepPurple.withOpacity(0.04),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: height * 0.018,
                    horizontal: width * 0.035,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            height: width * 0.11,
                            width: width * 0.11,
                            decoration: BoxDecoration(
                              gradient: highlighted
                                  ? LinearGradient(
                                colors: [
                                  AppColors.white.withOpacity(0.28),
                                  AppColors.white.withOpacity(0.12),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                                  : const LinearGradient(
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
                                  color: AppColors.deepPurple.withOpacity(
                                    highlighted ? 0.0 : 0.30,
                                  ),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Icon(
                              icon,
                              color: AppColors.white,
                              size: width * 0.058,
                            ),
                          ),
                          Container(
                            height: 26,
                            width: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: highlighted
                                  ? AppColors.white.withOpacity(0.18)
                                  : AppColors.deepPurple.withOpacity(0.10),
                            ),
                            child: Icon(
                              Icons.north_east_rounded,
                              size: 14,
                              color: highlighted
                                  ? AppColors.white
                                  : AppColors.deepPurple,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: height * 0.014),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: titleColor,
                          fontSize: width * 0.032,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: height * 0.004),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          amount,
                          style: TextStyle(
                            color: amountColor,
                            fontSize: width * 0.056,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                      SizedBox(height: height * 0.01),
                      Container(
                        height: 3,
                        width: width * 0.09,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: highlighted
                              ? AppColors.white.withOpacity(0.55)
                              : AppColors.deepPurple.withOpacity(0.45),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _legendItem(
      Color color,
      String title,
      String amount,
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
            amount,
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
}

// Donut Chart
class ExpenseChartPainter extends CustomPainter {
  final double progress;

  ExpenseChartPainter({this.progress = 1.0});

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

    final expenses = [
      {'amount': 8500.0, 'color': AppColors.foodColor},
      {'amount': 6200.0, 'color': AppColors.shoppingColor},
      {'amount': 4000.0, 'color': AppColors.travelColor},
      {'amount': 6050.0, 'color': AppColors.otherColor},
    ];

    final total = expenses.fold<double>(
      0,
          (sum, e) => sum + (e['amount'] as double),
    );

    double startAngle = -math.pi / 2;

    for (final expense in expenses) {
      final amount = expense['amount'] as double;
      final color = expense['color'] as Color;
      final fullSweep = (amount / total) * fullCircle;

      final sweepAngle = math.max(0.0, (fullSweep - gap)) * progress;

      paint.color = color;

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
  bool shouldRepaint(covariant ExpenseChartPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
