import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_profile.dart';

class ProfileFetchService {
  final _db = FirebaseFirestore.instance;

  Stream<UserProfile> streamProfile(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      final data = doc.data() ?? {};
      return UserProfile.fromMap(data);
    });
  }
}