
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:spendora/screens/authentication/auth_screen.dart';
import 'package:spendora/screens/about_screen/about_spendora_screen.dart';
import 'package:spendora/screens/help_support_screen/help_support_screen.dart';
import 'package:spendora/screens/set_budget_screen/set_budget_screen.dart';
import 'package:spendora/screens/profile_screen/choose_avatar_screen.dart';
import 'package:spendora/services/avatar_service.dart';
import 'package:spendora/screens/settings_screen/settings_screen.dart';
import 'package:spendora/utils/app_colors.dart';
import 'package:spendora/widgets/bottom_nav.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? get _user => FirebaseAuth.instance.currentUser;

  String get _name {
    final name = _user?.displayName?.trim();
    return (name == null || name.isEmpty) ? 'User' : name;
  }

  String get _email {
    final email = _user?.email?.trim();
    return (email == null || email.isEmpty)
        ? 'No email available'
        : email;
  }

  double _budget = 0;
  bool _isBudgetLoading = true;
  bool _notifications = true;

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

  @override
  void initState() {
    super.initState();
    _loadSelectedAvatar();
    _loadBudget();
  }

  // ---------------- LOAD AVATAR ----------------

  Future<void> _loadSelectedAvatar() async {
    try {
      final avatarId = await AvatarService.getSelectedAvatar();

      if (!mounted) return;

      setState(() {
        _selectedAvatarId = avatarId;
      });
    } catch (e) {
      debugPrint('Error loading selected avatar: $e');
    }
  }

  // ---------------- LOAD MONTHLY BUDGET ----------------

  Future<void> _loadBudget() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (!mounted) return;

      setState(() {
        _isBudgetLoading = false;
      });
      return;
    }

    try {
      final now = DateTime.now();

      final monthKey =
          '${now.year}-${now.month.toString().padLeft(2, '0')}';

      final document = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('budgets')
          .doc(monthKey)
          .get();

      if (!mounted) return;

      setState(() {
        _budget = document.exists
            ? (document.data()?['amount'] as num?)?.toDouble() ?? 0
            : 0;

        _isBudgetLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading budget: $e');

      if (!mounted) return;

      setState(() {
        _isBudgetLoading = false;
      });
    }
  }

  // ---------------- OPEN SET BUDGET ----------------

  Future<void> _openSetBudget() async {
    final result = await Navigator.push<double>(
      context,
      MaterialPageRoute(
        builder: (_) => const SetBudgetScreen(),
      ),
    );

    if (!mounted) return;

    if (result != null) {
      setState(() {
        _budget = result;
        _isBudgetLoading = false;
      });
    }
  }

  // ---------------- OPEN AVATAR PICKER ----------------

  Future<void> _openAvatarPicker() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => const ChooseAvatarScreen(),
      ),
    );

    if (!mounted) return;

    if (result != null) {
      setState(() {
        _selectedAvatarId = result;
      });
    }
  }

  // ---------------- LOGOUT ----------------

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
          content: Text(
            'Unable to logout. Please try again.',
          ),
        ),
      );
    }
  }

  // ---------------- CONFIRM LOGOUT ----------------

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text(
          'Logout',
          style: TextStyle(
            color: AppColors.primaryText,
            fontWeight: FontWeight.w700,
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
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: AppColors.secondaryText,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _logout();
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

  // ---------------- BUILD ----------------

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth * 0.05;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      bottomNavigationBar: BottomNav(
        selectedIndex: 3,
        onItemTapped: (_) {},
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(context),

            Transform.translate(
              offset: const Offset(0, -65),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                ),
                child: Column(
                  children: [
                    _buildProfileCard(),
                    const SizedBox(height: 20),
                    _buildMenuCard(),
                    const SizedBox(height: 20),
                    const Text(
                      'Spendora • Spend Smarter. Save Better.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.lightText,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 0),
          ],
        ),
      ),
    );
  }

  // ---------------- HEADER ----------------

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      height: MediaQuery.of(context).size.height * 0.29,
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
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -45,
            right: -25,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                color: AppColors.white.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: 10,
            left: -45,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: AppColors.white.withOpacity(0.07),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 12,
              left: 22,
              right: 12,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Profile',
                  style: TextStyle(
                    color: AppColors.whiteText,
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SettingsScreen(),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.settings_outlined,
                    color: AppColors.whiteText,
                    size: 27,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- PROFILE CARD ----------------

  Widget _buildProfileCard() {
    final photoUrl = _user?.photoURL;
    final screenWidth = MediaQuery.of(context).size.width;

    final avatarRadius = screenWidth * 0.14;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 22),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: AppColors.cardBorder,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 18,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        children: [
          Transform.translate(
            offset: const Offset(0, -45),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: (avatarRadius * 2) + 8,
                  height: (avatarRadius * 2) + 8,
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primaryPurple,
                        AppColors.deepPurple,
                      ],
                    ),
                  ),
                  child: ClipOval(
                    child: SizedBox(
                      width: avatarRadius * 2,
                      height: avatarRadius * 2,
                      child: _selectedAvatarId != null &&
                          _avatarImages.containsKey(_selectedAvatarId)
                          ? Image.asset(
                        _avatarImages[_selectedAvatarId]!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildDefaultProfileImage(
                            avatarRadius,
                          );
                        },
                      )
                          : photoUrl != null && photoUrl.isNotEmpty
                          ? Image.network(
                        photoUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildDefaultProfileImage(
                            avatarRadius,
                          );
                        },
                      )
                          : _buildDefaultProfileImage(avatarRadius),
                    ),
                  ),
                ),

                Positioned(
                  bottom: 2,
                  right: -3,
                  child: Material(
                    color: AppColors.lightPurple,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: _openAvatarPicker,
                      customBorder: const CircleBorder(),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.cardBackground,
                            width: 3,
                          ),
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          size: 19,
                          color: AppColors.buttonPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Transform.translate(
            offset: const Offset(0, -32),
            child: Column(
              children: [
                Text(
                  _name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _email,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 0),
        ],
      ),
    );
  }

  Widget _buildDefaultProfileImage(double radius) {
    return Image.asset(
      'assets/images/profile.png',
      width: radius * 2,
      height: radius * 2,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Icon(
          Icons.person_rounded,
          size: radius,
          color: AppColors.primaryPurple,
        );
      },
    );
  }

  // ---------------- MENU CARD ----------------

  Widget _buildMenuCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: AppColors.cardBorder,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 18,
            offset: Offset(0, 7),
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
                  _isBudgetLoading
                      ? 'Loading...'
                      : '₹${_budget.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: const BoxDecoration(
                    color: AppColors.lightPurple,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.edit_rounded,
                    size: 15,
                    color: AppColors.buttonPrimary,
                  ),
                ),
              ],
            ),
            onTap: _openSetBudget,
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
              onChanged: (value) {
                setState(() => _notifications = value);
              },
            ),
            onTap: () {
              setState(() => _notifications = !_notifications);
            },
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
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AboutSpendoraScreen(),
                ),
              );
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
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => HelpSupportScreen(),
                ),
              );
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

// ---------------- MENU TILE ----------------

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
    final isDanger = color == AppColors.expenseRed;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 11,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                icon,
                size: 21,
                color: isDanger
                    ? AppColors.expenseRed
                    : AppColors.buttonPrimary,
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

// ---------------- DIVIDER ----------------

class _MenuDivider extends StatelessWidget {
  const _MenuDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Divider(
        height: 1,
        thickness: 1,
        color: AppColors.divider,
      ),
    );
  }
}
