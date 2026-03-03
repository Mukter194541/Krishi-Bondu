import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ScanHistoryService {
  Future<void> addScan({
    required String label,
    required String title,
    required String status,
    required String severity,
    required double confidence,
    required String crop,
    String locationName = "",
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw Exception("Not logged in");

    await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .collection("scan_history")
        .add({
      "label": label,
      "title": title,
      "status": status,
      "severity": severity,
      "confidence": confidence,
      "crop": crop,
      "locationName": locationName,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }
}