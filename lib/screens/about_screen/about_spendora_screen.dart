
import 'package:flutter/material.dart';
import 'package:spendora/utils/app_colors.dart';

class AboutSpendoraScreen extends StatelessWidget {
  const AboutSpendoraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth * 0.06;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(context),

            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
              ),
              child: Column(
                children: [
                  const SizedBox(height: 25),

                  _buildAppInfo(),

                  const SizedBox(height: 22),

                  _buildDescription(),

                  const SizedBox(height: 22),

                  _buildFeatures(),

                  const SizedBox(height: 22),

                  _buildMissionCard(),

                  const SizedBox(height: 25),

                  const Text(
                    'Spendora • Spend Smarter. Save Better.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.lightText,
                    ),
                  ),

                  const SizedBox(height: 25),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      height: MediaQuery.of(context).size.height * 0.25,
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
      child: Padding(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 10,
          left: 10,
          right: 20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: AppColors.whiteText,
              ),
            ),

            const SizedBox(height: 15),

            const Padding(
              padding: EdgeInsets.only(left: 12),
              child: Text(
                'About Spendora',
                style: TextStyle(
                  color: AppColors.whiteText,
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.only(left: 12, top: 5),
              child: Text(
                'Know more about your money companion',
                style: TextStyle(
                  color: AppColors.whiteText,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 25,
        horizontal: 18,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.cardBorder,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 15,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 85,
            width: 85,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryPurple,
                  AppColors.deepPurple,
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.account_balance_wallet_rounded,
              color: AppColors.white,
              size: 43,
            ),
          ),

          const SizedBox(height: 15),

          const Text(
            'Spendora',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryText,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'Spend Smarter. Save Better.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescription() {
    return _buildCard(
      title: 'About the App',
      child: const Text(
        'Spendora is a personal finance management app '
            'designed to help you keep track of your income, '
            'expenses and budget. It makes managing your daily '
            'finances simpler and helps you understand your '
            'spending habits.',
        style: TextStyle(
          fontSize: 14,
          height: 1.7,
          color: AppColors.secondaryText,
        ),
      ),
    );
  }

  Widget _buildFeatures() {
    final features = [
      (
      Icons.receipt_long_rounded,
      'Expense Tracking',
      'Record and manage your daily expenses.',
      ),
      (
      Icons.account_balance_wallet_rounded,
      'Budget Management',
      'Set a budget and keep track of your spending.',
      ),
      (
      Icons.bar_chart_rounded,
      'Analytics',
      'Understand your spending through insights.',
      ),
      (
      Icons.notifications_active_outlined,
      'Reminders',
      'Stay updated with important reminders.',
      ),
      (
      Icons.person_rounded,
      'Personalized Profile',
      'Customize your profile with your own avatar.',
      ),
    ];

    return _buildCard(
      title: 'App Features',
      child: Column(
        children: features.map((feature) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.lightPurple,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    feature.$1,
                    color: AppColors.buttonPrimary,
                    size: 22,
                  ),
                ),

                const SizedBox(width: 13),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        feature.$2,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryText,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        feature.$3,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMissionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.darkPurple,
            AppColors.primaryPurple,
          ],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.favorite_rounded,
            color: AppColors.white,
            size: 30,
          ),

          SizedBox(height: 12),

          Text(
            'Our Goal',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.whiteText,
            ),
          ),

          SizedBox(height: 8),

          Text(
            'Making personal finance management '
                'simple, organized and easier for everyone.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.6,
              color: AppColors.whiteText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.cardBorder,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 15,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryText,
            ),
          ),

          const SizedBox(height: 15),

          child,
        ],
      ),
    );
  }
}
