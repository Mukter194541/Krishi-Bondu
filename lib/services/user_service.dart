import 'package:cloud_firestore/cloud_firestore.dart';

class UserService {
  final _db = FirebaseFirestore.instance;

  Future<void> createUserProfile({
    required String uid,
    required String name,
    required String email,
  }) async {
    await _db.collection("users").doc(uid).set({
      "name": name,
      "email": email,
      "photoUrl": null,
      "language": "EN",
      "createdAt": FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> updateName({
    required String uid,
    required String name,
  }) async {
    await _db.collection("users").doc(uid).set({
      "name": name,
    }, SetOptions(merge: true));
  }

  Future<void> updatePhotoUrl({
    required String uid,
    required String photoUrl,
  }) async {
    await _db.collection("users").doc(uid).set({
      "photoUrl": photoUrl,
    }, SetOptions(merge: true));
  }

  Future<void> updateLanguage({
    required String uid,
    required String language, // "EN" or "BN"
  }) async {
    await _db.collection("users").doc(uid).set({
      "language": language,
    }, SetOptions(merge: true));
  }


}