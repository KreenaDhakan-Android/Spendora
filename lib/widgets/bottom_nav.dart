import 'package:flutter/material.dart';
import 'package:spendora/screens/all_expenses_screen/all_expenses_screen.dart';
import '../utils/app_colors.dart';
import '../services/expense_data_service.dart';
import 'package:spendora/models/expense_model.dart';
import 'package:spendora/screens/add_expense_screen/add_expense_screen.dart';
import 'package:spendora/screens/dashboard_screen/dashboard_screen.dart';
import 'package:spendora/screens/analytics_screen/analytics_screen.dart';
import 'package:spendora/screens/profile_screen/profile_screen.dart';

class BottomNav extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;

  const BottomNav({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  // Handles tab navigation (Home / Analytics / Profile)
  void _navigate(BuildContext context, int index) {
    if (index == selectedIndex) return;

    Widget? screen;
    if (index == 0) {
      screen = const DashboardScreen();
    } else if (index == 1) {
      screen = const AnalyticsScreen();
    } else if (index == 2) {
      screen = const AllExpensesScreen();
    }
    else if (index == 3) {
      screen = const ProfileScreen();
    }

    // History is not built yet
    if (screen == null) return;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (_, __, ___) => screen!,
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  // Opens Add Expense screen and saves the returned expense
  Future<void> _openAddExpense(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddExpenseScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final width = screenSize.width;
    final buttonSize = (width * 0.15).clamp(52.0, 62.0);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepPurple.withOpacity(0.10),
            blurRadius: 22,
            spreadRadius: 2,
            offset: const Offset(0, -6),
          ),
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 18,
            spreadRadius: 1,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: (screenSize.height * 0.09).clamp(68.0, 84.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _navItem(context, Icons.home_rounded, 'Home', 0, width),
              _navItem(
                context,
                Icons.analytics_outlined,
                'Analytics',
                1,
                width,
              ),

              // Center Add Button
              Material(
                color: AppColors.transparent,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: () => _openAddExpense(context),
                  customBorder: const CircleBorder(),
                  splashColor: AppColors.white.withOpacity(0.25),
                  highlightColor: AppColors.white.withOpacity(0.10),
                  child: Container(
                    height: buttonSize,
                    width: buttonSize,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.primaryPurple,
                          AppColors.deepPurple,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.white,
                        width: 4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.deepPurple.withOpacity(0.40),
                          blurRadius: 18,
                          spreadRadius: 3,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Container(
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.white.withOpacity(0.25),
                          width: 1.2,
                        ),
                      ),
                      child: const Icon(
                        Icons.add_rounded,
                        color: AppColors.white,
                        size: 34,
                      ),
                    ),
                  ),
                ),
              ),

              _navItem(
                context,
                Icons.history_rounded,
                'History',
                2,
                width,
              ),
              _navItem(
                context,
                Icons.person_outline_rounded,
                'Profile',
                3,
                width,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(
      BuildContext context,
      IconData icon,
      String title,
      int index,
      double width,
      ) {
    final isSelected = selectedIndex == index;

    return SizedBox(
      width: width * 0.17,
      child: Material(
        key: ValueKey('nav_item_$index'),
        color: AppColors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            onItemTapped(index);
            _navigate(context, index);
          },
          splashColor: AppColors.primaryPurple.withOpacity(0.18),
          highlightColor: AppColors.primaryPurple.withOpacity(0.07),
          borderRadius: BorderRadius.circular(18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Selected Indicator
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                height: 3,
                width: isSelected ? 20 : 0,
                margin: const EdgeInsets.only(bottom: 3),
                decoration: BoxDecoration(
                  color: AppColors.selectedNavigation,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              // Selected Icon Background
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                child: Ink(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.lightPurple
                        : AppColors.transparent,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: AnimatedScale(
                    scale: isSelected ? 1.12 : 1.0,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    child: Icon(
                      icon,
                      size: 24,
                      color: isSelected
                          ? AppColors.selectedNavigation
                          : AppColors.unselectedNavigation,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 4),

              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                style: TextStyle(
                  fontSize: (width * 0.028).clamp(10.5, 13.0),
                  fontWeight:
                  isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? AppColors.selectedNavigation
                      : AppColors.unselectedNavigation,
                ),
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
