
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AvatarService {
  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  static Future<void> saveAvatar(String avatarId) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Please sign in first.');
    }

    await _firestore.collection('users').doc(user.uid).set({
      'selectedAvatar': avatarId,
    }, SetOptions(merge: true));
  }

  static Future<String?> getSelectedAvatar() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return null;

    final document =
    await _firestore.collection('users').doc(user.uid).get();

    return document.data()?['selectedAvatar'] as String?;
  }
}
