
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NotificationPreferenceService {
  NotificationPreferenceService._();

  static final NotificationPreferenceService instance =
  NotificationPreferenceService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static const Map<String, bool> defaultPreferences = {
    'allNotifications': true,
    'expenseAdded': true,
    'dailyExpenseReminder': false,
    'budgetLimitAlert': true,
    'budgetExceeded': true,
    'weeklySummary': false,
    'monthlyReport': true,
    'securityAlerts': true,
    'appUpdates': false,
  };

  DocumentReference<Map<String, dynamic>> get _preferenceDocument {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('notification_preferences')
        .doc('settings');
  }

  // Load preferences. Missing settings use the default values.
  Future<Map<String, bool>> getPreferences() async {
    final snapshot = await _preferenceDocument.get();

    final preferences = Map<String, bool>.from(
      defaultPreferences,
    );

    if (snapshot.exists) {
      final data = snapshot.data();

      if (data != null) {
        for (final key in defaultPreferences.keys) {
          final value = data[key];

          if (value is bool) {
            preferences[key] = value;
          }
        }
      }
    }

    return preferences;
  }

  // Save one preference.
  Future<void> updatePreference({
    required String key,
    required bool value,
  }) async {
    if (!defaultPreferences.containsKey(key)) {
      throw Exception('Invalid notification preference.');
    }

    await _preferenceDocument.set(
      {
        key: value,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  // Check whether a notification type is enabled.
  Future<bool> isEnabled(String key) async {
    final preferences = await getPreferences();

    return preferences['allNotifications'] == true &&
        preferences[key] == true;
  }
}
