
import 'package:flutter/material.dart';
import 'package:spendora/utils/app_colors.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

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

                  _buildTermsSection(
                    icon: Icons.info_outline_rounded,
                    title: '1. Acceptance of Terms',
                    content:
                    'By accessing or using Spendora, you agree to follow '
                        'these Terms & Conditions. If you do not agree with '
                        'these terms, please do not use the application.',
                  ),

                  _buildTermsSection(
                    icon: Icons.person_outline_rounded,
                    title: '2. User Account',
                    content:
                    'To access certain features, you may need to create '
                        'an account.\n\n'
                        '• You must provide accurate account information.\n'
                        '• You are responsible for keeping your login '
                        'credentials secure.\n'
                        '• You are responsible for activities performed '
                        'through your account.\n'
                        '• Notify us if you suspect unauthorized access '
                        'to your account.',
                  ),

                  _buildTermsSection(
                    icon: Icons.account_balance_wallet_outlined,
                    title: '3. Use of the Application',
                    content:
                    'Spendora is designed to help you track expenses, '
                        'manage budgets, view financial summaries, and '
                        'organize your personal financial records.\n\n'
                        'You agree to use the application only for lawful '
                        'purposes and not to:\n\n'
                        '• Misuse or disrupt the application.\n'
                        '• Attempt unauthorized access to the application '
                        'or its systems.\n'
                        '• Upload harmful, misleading, or unlawful content.\n'
                        '• Interfere with other users or application services.',
                  ),

                  _buildTermsSection(
                    icon: Icons.edit_note_rounded,
                    title: '4. User Data and Information',
                    content:
                    'You are responsible for the accuracy of the expense, '
                        'budget, and other information you enter into Spendora.\n\n'
                        'Spendora displays information based on the data '
                        'provided by you. We are not responsible for incorrect '
                        'reports or calculations caused by inaccurate or '
                        'incomplete information.',
                  ),

                  _buildTermsSection(
                    icon: Icons.calculate_outlined,
                    title: '5. Financial Disclaimer',
                    content:
                    'Spendora is a personal expense tracking and budgeting '
                        'application. It is intended for informational and '
                        'organizational purposes only.\n\n'
                        'The application does not provide financial, investment, '
                        'tax, or legal advice. You should consult a qualified '
                        'professional before making important financial '
                        'decisions.',
                  ),

                  _buildTermsSection(
                    icon: Icons.cloud_outlined,
                    title: '6. Data Storage and Availability',
                    content:
                    'Spendora uses Firebase services to support account '
                        'authentication and data storage.\n\n'
                        'We aim to keep the application and its services '
                        'available, but we cannot guarantee uninterrupted '
                        'access. Temporary service interruptions may occur '
                        'due to maintenance, technical issues, or third-party '
                        'service availability.',
                  ),

                  _buildTermsSection(
                    icon: Icons.copyright_outlined,
                    title: '7. Intellectual Property',
                    content:
                    'The Spendora application, including its design, '
                        'branding, interface, graphics, and original content, '
                        'is protected by applicable intellectual property laws.\n\n'
                        'You may not copy, modify, distribute, or reproduce '
                        'application content without appropriate permission.',
                  ),

                  _buildTermsSection(
                    icon: Icons.block_outlined,
                    title: '8. Prohibited Activities',
                    content:
                    'You must not:\n\n'
                        '• Use Spendora for illegal activities.\n'
                        '• Attempt to reverse engineer or modify the app '
                        'without authorization.\n'
                        '• Introduce viruses or malicious software.\n'
                        '• Attempt to access another user’s account or data.\n'
                        '• Abuse or damage the application services.',
                  ),

                  _buildTermsSection(
                    icon: Icons.delete_outline_rounded,
                    title: '9. Account Suspension or Termination',
                    content:
                    'We reserve the right to restrict or suspend access '
                        'to Spendora if these Terms & Conditions are violated '
                        'or if the application is being misused.\n\n'
                        'You may also stop using the application and request '
                        'account deletion through the available support '
                        'process.',
                  ),

                  _buildTermsSection(
                    icon: Icons.update_rounded,
                    title: '10. Changes to These Terms',
                    content:
                    'We may update these Terms & Conditions when '
                        'necessary. Updated terms will be displayed on this '
                        'page. Continued use of Spendora after changes are '
                        'published means you accept the updated terms.',
                  ),

                  _buildTermsSection(
                    icon: Icons.gavel_rounded,
                    title: '11. Limitation of Liability',
                    content:
                    'To the extent permitted by applicable law, Spendora '
                        'and its developers will not be liable for indirect '
                        'or consequential losses arising from the use of '
                        'the application, loss of data, service interruptions, '
                        'or reliance on information displayed in the app.',
                  ),

                  _buildTermsSection(
                    icon: Icons.mail_outline_rounded,
                    title: '12. Contact Us',
                    content:
                    'If you have questions or concerns about these '
                        'Terms & Conditions, please contact us through the '
                        'Help & Support section of the Spendora application.',
                  ),

                  const SizedBox(height: 12),

                  Center(
                    child: Text(
                      'Thank you for choosing Spendora!',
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
                      'Terms & Conditions',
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
                  'Terms of using Spendora',
                  style: TextStyle(
                    fontSize: size.width * 0.045,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Please read these terms carefully before using the app.',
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
            Icons.description_outlined,
            color: AppColors.deepPurple,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'These terms explain the rules and responsibilities '
                  'that apply when you use Spendora. Please review them '
                  'before continuing.',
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

  Widget _buildTermsSection({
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
