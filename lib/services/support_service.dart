
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SupportService {
  static Future<void> submitRequest({
    required String type,
    required String subject,
    required String description,
  }) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Please sign in to submit a support request.');
    }

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('support_requests')
        .add({
      'type': type,
      'subject': subject.trim(),
      'description': description.trim(),
      'status': 'Pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
