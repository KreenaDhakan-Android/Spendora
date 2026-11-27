
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class DeleteAccountService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  static Future<void> deleteAccount({
    String? password,
    bool useGoogle = false,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('No user is currently signed in.');
    }

    final providers = user.providerData.map((p) => p.providerId).toList();

    // Reauthenticate Email/Password users.
    if (!useGoogle && providers.contains('password')) {
      if (password == null || password.isEmpty) {
        throw Exception('Please enter your current password.');
      }

      final email = user.email;

      if (email == null || email.isEmpty) {
        throw Exception('Your account email could not be found.');
      }

      final credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );

      await user.reauthenticateWithCredential(credential);
    }

    // Reauthenticate Google users.
    else if (useGoogle && providers.contains('google.com')) {
      final googleSignIn = GoogleSignIn.instance;

      await googleSignIn.initialize();

      final googleUser = await googleSignIn.authenticate();
      final googleAuth = googleUser.authentication;

      if (googleAuth.idToken == null) {
        throw Exception('Google authentication failed. Please try again.');
      }

      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      await user.reauthenticateWithCredential(credential);
    } else {
      throw Exception('The selected sign-in method is not linked to this account.');
    }

    // Remove Firestore data before deleting the authentication account.
    await _deleteUserFirestoreData(user.uid);

    // Delete Firebase Authentication account.
    await user.delete();

    // Sign out of the Google account on this device, if applicable.
    if (providers.contains('google.com')) {
      final googleSignIn = GoogleSignIn.instance;
      await googleSignIn.initialize();
      await googleSignIn.signOut();
    }
  }

  static Future<void> _deleteUserFirestoreData(String uid) async {
    final userRef = _firestore.collection('users').doc(uid);

    final subcollections = [
      'expenses',
      'budgets',
      'expense_categories',
      'notifications',
      'support_requests',
    ];

    for (final collectionName in subcollections) {
      final collectionRef = userRef.collection(collectionName);

      while (true) {
        final snapshot = await collectionRef.limit(450).get();

        if (snapshot.docs.isEmpty) {
          break;
        }

        final batch = _firestore.batch();

        for (final document in snapshot.docs) {
          batch.delete(document.reference);
        }

        await batch.commit();
      }
    }

    // Delete the user's parent document last.
    await userRef.delete();
  }
}
