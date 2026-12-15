import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Returns the Firestore document id of the logged-in NGO, or null.
Future<String?> getCurrentNgoId() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return null;

  for (final collection in ['NGOs', 'Organization', 'AllOfTheAbove']) {
    final result = await FirebaseFirestore.instance
        .collection(collection)
        .where('uid', isEqualTo: user.uid)
        .limit(1)
        .get();
    if (result.docs.isNotEmpty) return result.docs.first.id;
  }
  return null;
}