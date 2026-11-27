
import 'package:flutter/material.dart';
import 'package:spendora/services/notification_preference_service.dart';
import 'package:spendora/utils/app_colors.dart';

class NotificationPreferencesScreen extends StatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  State<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends State<NotificationPreferencesScreen> {
  Map<String, bool> _preferences = {
    ...NotificationPreferenceService.defaultPreferences,
  };

  bool _isLoading = true;
  final Set<String> _savingKeys = {};

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final preferences =
      await NotificationPreferenceService.instance.getPreferences();

      if (!mounted) return;

      setState(() {
        _preferences = preferences;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to load preferences: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _updatePreference(String key, bool value) async {
    final oldValue = _preferences[key] ?? false;

    setState(() {
      _preferences[key] = value;
      _savingKeys.add(key);
    });

    try {
      await NotificationPreferenceService.instance.updatePreference(
        key: key,
        value: value,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _preferences[key] = oldValue;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save notification preference.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _savingKeys.remove(key);
        });
      }
    }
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
                  'Notification Preferences',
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

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 10),
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
              color: AppColors.secondaryText,
            ),
          ),
        ),
        Container(
          width: double.infinity,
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
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildPreferenceTile({
    required String key,
    required String title,
    required String subtitle,
    bool enabled = true,
  }) {
    final isSaving = _savingKeys.contains(key);

    return Material(
      type: MaterialType.transparency,
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 5,
        ),
        value: _preferences[key] ?? false,
        onChanged: enabled && !isSaving
            ? (value) => _updatePreference(key, value)
            : null,
        activeColor: AppColors.buttonPrimary,
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryText,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.secondaryText,
              height: 1.4,
            ),
          ),
        ),
        secondary: isSaving
            ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.buttonPrimary,
          ),
        )
            : null,
      ),
    );
  }

  Widget _buildDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Divider(
        height: 1,
        thickness: 1,
        color: AppColors.divider,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final allEnabled = _preferences['allNotifications'] ?? true;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: _isLoading
                ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.buttonPrimary,
              ),
            )
                : RefreshIndicator(
              color: AppColors.buttonPrimary,
              onRefresh: _loadPreferences,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  size.width * 0.05,
                  0,
                  size.width * 0.05,
                  24,
                ),
                child: Transform.translate(
                  offset: const Offset(0, -24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSection(
                        title: 'General',
                        icon: Icons.notifications_active_outlined,
                        children: [
                          _buildPreferenceTile(
                            key: 'allNotifications',
                            title: 'Push Notifications',
                            subtitle:
                            'Enable or disable all Spendora notifications.',
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      _buildSection(
                        title: 'Expenses',
                        icon: Icons.receipt_long_outlined,
                        children: [
                          _buildPreferenceTile(
                            key: 'expenseAdded',
                            title: 'Expense Added',
                            subtitle:
                            'Get notified when a new expense is added.',
                            enabled: allEnabled,
                          ),
                          _buildDivider(),
                          _buildPreferenceTile(
                            key: 'dailyExpenseReminder',
                            title: 'Daily Expense Reminder',
                            subtitle:
                            'Get a reminder to record your daily expenses.',
                            enabled: allEnabled,
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      _buildSection(
                        title: 'Budget',
                        icon: Icons.account_balance_wallet_outlined,
                        children: [
                          _buildPreferenceTile(
                            key: 'budgetLimitAlert',
                            title: 'Budget Limit Alert',
                            subtitle:
                            'Get notified when your spending reaches 80% or 90% of your budget.',
                            enabled: allEnabled,
                          ),
                          _buildDivider(),
                          _buildPreferenceTile(
                            key: 'budgetExceeded',
                            title: 'Budget Exceeded',
                            subtitle:
                            'Get notified when your spending exceeds your monthly budget.',
                            enabled: allEnabled,
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      _buildSection(
                        title: 'Reports & Analytics',
                        icon: Icons.analytics_outlined,
                        children: [
                          _buildPreferenceTile(
                            key: 'weeklySummary',
                            title: 'Weekly Summary',
                            subtitle:
                            'Receive a summary of your weekly spending.',
                            enabled: allEnabled,
                          ),
                          _buildDivider(),
                          _buildPreferenceTile(
                            key: 'monthlyReport',
                            title: 'Monthly Report',
                            subtitle:
                            'Receive your monthly expense overview.',
                            enabled: allEnabled,
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      _buildSection(
                        title: 'Account & Updates',
                        icon: Icons.security_outlined,
                        children: [
                          _buildPreferenceTile(
                            key: 'securityAlerts',
                            title: 'Security Alerts',
                            subtitle:
                            'Receive important account security notifications.',
                            enabled: allEnabled,
                          ),
                          _buildDivider(),
                          _buildPreferenceTile(
                            key: 'appUpdates',
                            title: 'App Updates',
                            subtitle:
                            'Stay informed about new Spendora features.',
                            enabled: allEnabled,
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.lightPurple,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: AppColors.buttonPrimary,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'You can change your notification '
                                    'preferences anytime. Turning off '
                                    'notifications will disable all '
                                    'notification categories.',
                                style: TextStyle(
                                  color: AppColors.primaryText,
                                  fontSize: 12,
                                  height: 1.5,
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
            ),
          ),
        ],
      ),
    );
  }
}
