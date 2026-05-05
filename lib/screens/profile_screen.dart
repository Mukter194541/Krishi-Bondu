import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile.dart';
import '../services/profile_fetch_service.dart';
import '../services/user_service.dart';

// ─── PersonalInfo Model ───────────────────────────────────────────────────────
class PersonalInfo {
  final String fullName;
  final String email;
  final String phone;
  final String age;
  final String address;

  PersonalInfo({
    this.fullName = '',
    this.email = '',
    this.phone = '',
    this.age = '',
    this.address = '',
  });

  factory PersonalInfo.fromMap(Map<String, dynamic> map) => PersonalInfo(
    fullName: map['fullName'] ?? '',
    email: map['email'] ?? '',
    phone: map['phone'] ?? '',
    age: map['age'] ?? '',
    address: map['address'] ?? '',
  );

  Map<String, dynamic> toMap() => {
    'fullName': fullName,
    'email': email,
    'phone': phone,
    'age': age,
    'address': address,
  };
}

// ─── ProfileScreen ────────────────────────────────────────────────────────────
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _primary = Color(0xFF1E5C30); // coral-red matching screenshots

  bool _isEditMode = false;
  bool _isSaving = false;
  PersonalInfo? _cachedInfo;

  // Edit controllers
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _ageCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  // ── Firestore ──────────────────────────────────────────────────────────────
  Future<PersonalInfo> _fetchPersonalInfo(String uid) async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('personal_information')
        .doc('info')
        .get();
    if (doc.exists && doc.data() != null) {
      return PersonalInfo.fromMap(doc.data()!);
    }
    return PersonalInfo();
  }

  Future<void> _savePersonalInfo(String uid, PersonalInfo info) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('personal_information')
        .doc('info')
        .set(info.toMap(), SetOptions(merge: true));
  }

  // ── Enter edit mode ────────────────────────────────────────────────────────
  void _enterEditMode(PersonalInfo info, String displayName) {
    _nameCtrl.text = info.fullName.isNotEmpty ? info.fullName : displayName;
    _phoneCtrl.text = info.phone;
    _ageCtrl.text = info.age;
    _addressCtrl.text = info.address;
    setState(() => _isEditMode = true);
  }

  // ── Save changes ───────────────────────────────────────────────────────────
  Future<void> _saveChanges(String uid, String email) async {
    setState(() => _isSaving = true);

    final newName = _nameCtrl.text.trim();
    if (newName.isNotEmpty) {
      await UserService().updateName(uid: uid, name: newName);
    }

    final updated = PersonalInfo(
      fullName: newName,
      email: email,
      phone: _phoneCtrl.text.trim(),
      age: _ageCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
    );

    await _savePersonalInfo(uid, updated);

    setState(() {
      _cachedInfo = updated;
      _isSaving = false;
      _isEditMode = false;
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Profile updated ✅")),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: Colors.white,
      body: uid == null
          ? const Center(child: Text("Not logged in"))
          : StreamBuilder<UserProfile>(
        stream: ProfileFetchService().streamProfile(uid),
        builder: (context, snap) {
          final name = snap.data?.name ?? "User";
          final email = snap.data?.email ??
              FirebaseAuth.instance.currentUser?.email ?? "";
          final firstLetter =
          name.isNotEmpty ? name[0].toUpperCase() : "U";

          return FutureBuilder<PersonalInfo>(
            future: _cachedInfo != null
                ? Future.value(_cachedInfo)
                : _fetchPersonalInfo(uid).then((v) {
              _cachedInfo = v;
              return v;
            }),
            builder: (context, infoSnap) {
              final info = _cachedInfo ??
                  infoSnap.data ??
                  PersonalInfo(email: email, fullName: name);

              return Column(
                children: [
                  // ── Header ─────────────────────────────────────────
                  _buildHeader(firstLetter, name, email),

                  // ── Scrollable body ────────────────────────────────
                  Expanded(
                    child: SingleChildScrollView(
                      padding:
                      const EdgeInsets.fromLTRB(18, 20, 18, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Section title
                          Row(
                            children: const [
                              Icon(Icons.person,
                                  color: _primary, size: 22),
                              SizedBox(width: 8),
                              Text(
                                "Personal Information",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          // Cards
                          _isEditMode
                              ? _buildEditCards(email)
                              : _buildViewCards(info, name, email),

                          const SizedBox(height: 24),

                          // Buttons
                          _isEditMode
                              ? _buildEditButtons(uid, email)
                              : _buildViewButtons(info, name),

                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader(String firstLetter, String name, String email) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: _primary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      padding: const EdgeInsets.only(
          top: 52, bottom: 28, left: 18, right: 18),
      child: Column(
        children: [
          const Text(
            "My Profile",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 18),

          // First-letter avatar (no edit button on header)
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                firstLetter,
                style: const TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  color: _primary,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          Text(
            name,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            email,
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withOpacity(0.85),
            ),
          ),
        ],
      ),
    );
  }

  // ── View cards ──────────────────────────────────────────────────────────────
  Widget _buildViewCards(PersonalInfo info, String name, String email) {
    return Column(
      children: [
        _viewCard(Icons.person_outline, "Full Name",
            info.fullName.isNotEmpty ? info.fullName : name),
        _viewCard(Icons.email_outlined, "Email", email),
        _viewCard(Icons.phone_outlined, "Phone",
            info.phone.isNotEmpty ? info.phone : "—"),
        _viewCard(Icons.cake_outlined, "Age",
            info.age.isNotEmpty ? info.age : "—"),
        _viewCard(Icons.location_on_outlined, "Address",
            info.address.isNotEmpty ? info.address : "—"),
      ],
    );
  }

  Widget _viewCard(IconData icon, String label, String value) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF9E9E9E), size: 22),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF9E9E9E),
                      fontWeight: FontWeight.w500)),
              const SizedBox(height: 3),
              Text(value,
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A))),
            ],
          ),
        ],
      ),
    );
  }

  // ── Edit cards ──────────────────────────────────────────────────────────────
  Widget _buildEditCards(String email) {
    return Column(
      children: [
        _editCard(Icons.person_outline, "Full Name", _nameCtrl),
        _emailReadOnlyCard(email),
        _editCard(Icons.phone_outlined, "Phone", _phoneCtrl,
            keyboardType: TextInputType.phone),
        _editCard(Icons.cake_outlined, "Age", _ageCtrl,
            keyboardType: TextInputType.number),
        _editCard(Icons.location_on_outlined, "Address", _addressCtrl,
            maxLines: 2),
      ],
    );
  }

  Widget _editCard(
      IconData icon,
      String label,
      TextEditingController ctrl, {
        TextInputType keyboardType = TextInputType.text,
        int maxLines = 1,
      }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, color: const Color(0xFF9E9E9E), size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: ctrl,
              keyboardType: keyboardType,
              maxLines: maxLines,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A)),
              decoration: InputDecoration(
                labelText: label,
                labelStyle: const TextStyle(
                    fontSize: 12,
                    color: _primary,
                    fontWeight: FontWeight.w500),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emailReadOnlyCard(String email) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Row(
        children: [
          const Icon(Icons.email_outlined,
              color: Color(0xFF9E9E9E), size: 22),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Email",
                  style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF9E9E9E),
                      fontWeight: FontWeight.w500)),
              const SizedBox(height: 3),
              Text(email,
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF9E9E9E))),
            ],
          ),
        ],
      ),
    );
  }

  // ── View-mode buttons ───────────────────────────────────────────────────────
  Widget _buildViewButtons(PersonalInfo info, String name) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: _primary, width: 1.5),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            onPressed: () => _enterEditMode(info, name),
            child: const Text("Edit Profile",
                style: TextStyle(
                    color: _primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: _primary, width: 1.5),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
            child: const Text("Sign Out",
                style: TextStyle(
                    color: _primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15)),
          ),
        ),
      ],
    );
  }

  // ── Edit-mode buttons ───────────────────────────────────────────────────────
  Widget _buildEditButtons(String uid, String email) {
    return Column(
      children: [
        // Save Changes — full width filled
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              elevation: 0,
            ),
            onPressed: _isSaving ? null : () => _saveChanges(uid, email),
            child: _isSaving
                ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                  color: Colors.white, strokeWidth: 2.5),
            )
                : const Text("Save Changes",
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16)),
          ),
        ),
        const SizedBox(height: 10),
        // Cancel — full width outlined
        SizedBox(
          width: double.infinity,
          height: 54,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              side: const BorderSide(
                  color: Color(0xFFE0E0E0), width: 1.5),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () => setState(() => _isEditMode = false),
            child: const Text("Cancel",
                style: TextStyle(
                    color: Color(0xFF9E9E9E),
                    fontWeight: FontWeight.w600,
                    fontSize: 16)),
          ),
        ),
      ],
    );
  }
}
