import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/profile_fetch_service.dart';
import '../models/user_profile.dart';

import 'Drawer/crop_tips_screen.dart';
import 'Drawer/help_support_screen.dart';
import 'Drawer/privacy_policy_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 16),

              StreamBuilder<UserProfile>(
                stream: ProfileFetchService()
                    .streamProfile(FirebaseAuth.instance.currentUser!.uid),
                builder: (context, snap) {
                  final name = snap.data?.name ?? "Loading...";
                  final email = snap.data?.email ?? "";

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 28,
                          child: Icon(Icons.person),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                email,
                                style: TextStyle(
                                  color: Colors.black.withOpacity(0.6),
                                ),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 20),
              const Divider(),

              ListTile(
                leading: const Icon(
                  Icons.eco,
                  color: Color(0xFF00C853),
                ),
                title: const Text("Crop Tips"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CropTipsScreen()),
                  );
                },
              ),


              ListTile(
                leading: const Icon(
                  Icons.help_outline,
                  color: Colors.blue,
                ),
                title: const Text("Help & Support"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HelpSupportScreen()),
                  );
                },
              ),



              ListTile(
                leading: const Icon(
                  Icons.privacy_tip_outlined,
                  color: Colors.purple,
                ),
                title: const Text("Privacy Policy"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
                  );
                },
              ),


              const Spacer(),

              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.logout, color: Colors.red, size: 22),
                    label: const Text(
                      "Logout",
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: () async {
                      Navigator.pop(context);
                      await FirebaseAuth.instance.signOut();
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      // ✅ Home AppBar only
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F7F5),
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          "Krishi Bondu",
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        centerTitle: true,
      ),

      // Home content
      body: const Center(
        child: Text("Home Content Here"),
      ),
    );
  }
}