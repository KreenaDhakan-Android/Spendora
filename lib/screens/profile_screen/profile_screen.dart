import 'package:flutter/material.dart';
import 'package:spendora/screens/set_budget_screen/set_budget_screen.dart';
import 'package:spendora/screens/settings_screen/settings_screen.dart';
import 'package:spendora/utils/app_colors.dart';
import 'package:spendora/widgets/bottom_nav.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // TODO: replace with real user data
  final String _name = 'Kreena Dhakan';
  final String _email = 'kreena@gmail.com';

  double _budget = 30000;
  bool _darkMode = false;
  bool _notifications = true;

  Future<void> _openSetBudget() async {
    final result = await Navigator.push<double>(
      context,
      MaterialPageRoute(builder: (_) => const SetBudgetScreen()),
    );
    if (result != null) {
      setState(() => _budget = result);
    }
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Logout',
          style: TextStyle(
            color: AppColors.primaryText,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: const Text(
          'Are you sure you want to logout?',
          style: TextStyle(color: AppColors.secondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.secondaryText),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              // TODO: clear session and navigate to login screen
            },
            child: const Text(
              'Logout',
              style: TextStyle(
                color: AppColors.expenseRed,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      bottomNavigationBar: BottomNav(
        selectedIndex: 3,
        onItemTapped: (_) {},
      ),
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Column(
                children: [
                  Transform.translate(
                    offset: const Offset(0, -50),
                    child: _buildProfileCard(),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -26),
                    child: _buildMenuCard(),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -10),
                    child: const Text(
                      'Spendora • Spend Smarter. Save Better.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.lightText,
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
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.darkPurple, AppColors.primaryPurple],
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
            bottom: 20,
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
              top: MediaQuery.of(context).padding.top + 12,
              left: 20,
              right: 8,
              bottom: 70,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Profile',
                  style: TextStyle(
                    color: AppColors.whiteText,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.settings_outlined,
                    color: AppColors.whiteText,
                  ),
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => SettingsScreen()));
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [AppColors.primaryPurple, AppColors.deepPurple],
              ),
            ),
            child: CircleAvatar(
              radius: 44,
              backgroundColor: AppColors.lightPurple,
              child: ClipOval(
                child: Image.asset(
                  'assets/images/profile.png',
                  width: 88,
                  height: 88,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.person_rounded,
                    size: 52,
                    color: AppColors.primaryPurple,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _name,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _email,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          _MenuTile(
            icon: Icons.account_balance_wallet_outlined,
            title: 'My Budget',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '₹${_budget.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: const BoxDecoration(
                    color: AppColors.lightPurple,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.edit_rounded,
                    size: 14,
                    color: AppColors.buttonPrimary,
                  ),
                ),
              ],
            ),
            onTap: _openSetBudget,
          ),
          const _MenuDivider(),
          _MenuTile(
            icon: Icons.dark_mode_outlined,
            title: 'Dark Mode',
            trailing: Switch(
              value: _darkMode,
              activeColor: AppColors.white,
              activeTrackColor: AppColors.buttonPrimary,
              inactiveThumbColor: AppColors.white,
              inactiveTrackColor: AppColors.disabledButton,
              onChanged: (v) {
                setState(() => _darkMode = v);
                // TODO: apply theme change
              },
            ),
            onTap: () => setState(() => _darkMode = !_darkMode),
          ),
          const _MenuDivider(),
          _MenuTile(
            icon: Icons.notifications_none_rounded,
            title: 'Notifications',
            trailing: Switch(
              value: _notifications,
              activeColor: AppColors.white,
              activeTrackColor: AppColors.buttonPrimary,
              inactiveThumbColor: AppColors.white,
              inactiveTrackColor: AppColors.disabledButton,
              onChanged: (v) => setState(() => _notifications = v),
            ),
            onTap: () => setState(() => _notifications = !_notifications),
          ),
          const _MenuDivider(),
          _MenuTile(
            icon: Icons.info_outline_rounded,
            title: 'About Spendora',
            trailing: const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.lightText,
            ),
            onTap: () {
              // TODO: navigate to about screen
            },
          ),
          const _MenuDivider(),
          _MenuTile(
            icon: Icons.help_outline_rounded,
            title: 'Help & Support',
            trailing: const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.lightText,
            ),
            onTap: () {
              // TODO: navigate to help screen
            },
          ),
          const _MenuDivider(),
          _MenuTile(
            icon: Icons.logout_rounded,
            title: 'Logout',
            color: AppColors.expenseRed,
            iconBackground: AppColors.expenseRed.withOpacity(0.1),
            onTap: _confirmLogout,
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color color;
  final Color iconBackground;

  const _MenuTile({
    required this.icon,
    required this.title,
    this.trailing,
    this.onTap,
    this.color = AppColors.primaryText,
    this.iconBackground = AppColors.lightPurple,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDanger = color == AppColors.expenseRed;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 20,
                color: isDanger ? AppColors.expenseRed : AppColors.buttonPrimary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

class _MenuDivider extends StatelessWidget {
  const _MenuDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Divider(height: 1, thickness: 1, color: AppColors.divider),
    );
  }
}