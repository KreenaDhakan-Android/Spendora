
import 'package:flutter/material.dart';
import 'package:spendora/utils/app_colors.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                size.width * 0.05,
                20,
                size.width * 0.05,
                30,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildIntroCard(),
                  const SizedBox(height: 20),

                  _buildPolicySection(
                    icon: Icons.info_outline_rounded,
                    title: '1. Introduction',
                    content:
                    'Welcome to Spendora. Your privacy is important to us. '
                        'This Privacy Policy explains how Spendora collects, '
                        'uses, stores, and protects your information when you '
                        'use our application.',
                  ),

                  _buildPolicySection(
                    icon: Icons.person_outline_rounded,
                    title: '2. Information We Collect',
                    content:
                    'When you use Spendora, we may collect the following '
                        'information:\n\n'
                        '• Account information such as your email address.\n'
                        '• Expense details such as amount, category, date, '
                        'and description.\n'
                        '• Budget information and financial records that you '
                        'choose to enter.\n'
                        '• App preferences and notification-related settings.\n'
                        '• Support requests and feedback that you submit.',
                  ),

                  _buildPolicySection(
                    icon: Icons.settings_outlined,
                    title: '3. How We Use Your Information',
                    content:
                    'We use your information to:\n\n'
                        '• Provide and maintain Spendora features.\n'
                        '• Display expense summaries and financial reports.\n'
                        '• Help you manage expenses and budgets.\n'
                        '• Send notifications related to your app activity '
                        'and preferences.\n'
                        '• Respond to your support requests and feedback.\n'
                        '• Improve app performance and user experience.',
                  ),

                  _buildPolicySection(
                    icon: Icons.cloud_outlined,
                    title: '4. Data Storage and Security',
                    content:
                    'Spendora uses Firebase Authentication and Cloud '
                        'Firestore to manage account information and store '
                        'app data.\n\n'
                        'We take reasonable measures to protect your '
                        'information from unauthorized access, alteration, '
                        'or disclosure. However, no method of electronic '
                        'storage or internet transmission is completely secure.',
                  ),

                  _buildPolicySection(
                    icon: Icons.share_outlined,
                    title: '5. Data Sharing',
                    content:
                    'We do not sell or rent your personal information '
                        'to third parties.\n\n'
                        'Your information may be processed by service '
                        'providers, such as Firebase, when necessary to '
                        'operate the application and provide its features.',
                  ),

                  _buildPolicySection(
                    icon: Icons.notifications_none_rounded,
                    title: '6. Notifications',
                    content:
                    'Spendora may send notifications about reminders, '
                        'budgets, or other app activities. You can manage '
                        'notification permissions through your device settings '
                        'and available app preferences.',
                  ),

                  _buildPolicySection(
                    icon: Icons.delete_outline_rounded,
                    title: '7. Your Data and Account',
                    content:
                    'You are responsible for the information you enter '
                        'into Spendora.\n\n'
                        'If you want to request access to, correction of, or '
                        'deletion of your personal information, please contact '
                        'us through the Help & Support section of the app.\n\n'
                        'Some information may need to be retained where '
                        'required by applicable law or for legitimate '
                        'security purposes.',
                  ),

                  _buildPolicySection(
                    icon: Icons.child_care_outlined,
                    title: '8. Children’s Privacy',
                    content:
                    'Spendora is not intended for children under the age '
                        'of 13. We do not knowingly collect personal '
                        'information from children under 13.',
                  ),

                  _buildPolicySection(
                    icon: Icons.edit_document,
                    title: '9. Changes to This Policy',
                    content:
                    'We may update this Privacy Policy from time to time. '
                        'Any changes will be reflected on this page. We '
                        'encourage you to review this policy periodically.',
                  ),

                  _buildPolicySection(
                    icon: Icons.mail_outline_rounded,
                    title: '10. Contact Us',
                    content:
                    'If you have any questions or concerns about this '
                        'Privacy Policy or how your information is handled, '
                        'please contact us through the Help & Support section '
                        'of Spendora.',
                  ),

                  const SizedBox(height: 12),

                  Center(
                    child: Text(
                      'Thank you for using Spendora!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: size.width * 0.038,
                        fontWeight: FontWeight.w600,
                        color: AppColors.deepPurple,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.darkPurple,
            AppColors.primaryPurple,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -35,
            right: -25,
            child: _buildCircle(120),
          ),
          Positioned(
            top: 80,
            right: 80,
            child: _buildCircle(55),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).padding.top + 12,
              20,
              30,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: AppColors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: AppColors.white,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      'Privacy Policy',
                      style: TextStyle(
                        fontSize: size.width * 0.052,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  'Your privacy matters to us',
                  style: TextStyle(
                    fontSize: size.width * 0.045,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Learn how we handle and protect your information.',
                  style: TextStyle(
                    fontSize: size.width * 0.034,
                    color: AppColors.white.withOpacity(0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.white.withOpacity(0.07),
      ),
    );
  }

  Widget _buildIntroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.lightPurple,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.cardBorder,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.verified_user_outlined,
            color: AppColors.deepPurple,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'We believe your financial information should remain '
                  'private and protected. This policy explains our approach '
                  'to handling your data.',
              style: TextStyle(
                fontSize: 13,
                height: 1.6,
                color: AppColors.primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPolicySection({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(17),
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
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: AppColors.lightPurple,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  icon,
                  color: AppColors.buttonPrimary,
                  size: 19,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            content,
            style: const TextStyle(
              fontSize: 13,
              height: 1.7,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
