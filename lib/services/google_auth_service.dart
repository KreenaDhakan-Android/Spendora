import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  // Initialize Google Sign-In only once.
  static final Future<void> _initialization = _googleSignIn.initialize();

  /// Signs in with Google and returns the Firebase credential.
  static Future<UserCredential> signInWithGoogle() async {
    await _initialization;

    final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();
    final GoogleSignInAuthentication googleAuth = googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    return await FirebaseAuth.instance.signInWithCredential(credential);
  }

  /// Signs out of both Google and Firebase.
  static Future<void> signOut() async {
    await _initialization;
    await _googleSignIn.signOut();
    await FirebaseAuth.instance.signOut();
  }

  /// Also revokes the app's access, so the next sign-in shows the
  /// account picker with consent again.
  static Future<void> disconnect() async {
    await _initialization;
    await _googleSignIn.disconnect();
    await FirebaseAuth.instance.signOut();
  }
}