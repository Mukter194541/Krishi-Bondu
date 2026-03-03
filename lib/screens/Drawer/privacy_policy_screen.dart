import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F7F5),
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        title: const Text(
          "Privacy Policy",
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
        children: [
          _HeaderCard(),
          const SizedBox(height: 16),

          const _SectionTitle(number: "1", title: "Information We Collect"),
          const SizedBox(height: 10),
          _InfoCard(
            icon: Icons.camera_alt_rounded,
            iconColor: const Color(0xFF7C3AED),
            title: "Camera & Image Data",
            body:
            "We collect images of crops that you upload or capture via the camera to analyze for diseases. These images are processed by our AI algorithms.",
          ),
          _InfoCard(
            icon: Icons.location_on_rounded,
            iconColor: const Color(0xFF3B82F6),
            title: "Location Data",
            body:
            "With your permission, we may collect location data to provide region-specific farming advice and track disease outbreaks in your area.",
          ),

          const SizedBox(height: 18),

          const _SectionTitle(number: "2", title: "How We Use Your Data"),
          const SizedBox(height: 10),
          _BulletCard(
            icon: Icons.check_circle_rounded,
            iconColor: const Color(0xFF00C853),
            bullets: const [
              "To diagnose crop diseases accurately using AI models.",
              "To provide tailored treatment recommendations.",
              "To improve app functionality and user experience.",
            ],
          ),

          const SizedBox(height: 18),

          const _SectionTitle(number: "3", title: "Data Security"),
          const SizedBox(height: 10),
          _InfoCard(
            icon: Icons.lock_rounded,
            iconColor: const Color(0xFF00C853),
            title: "Secure Handling",
            body:
            "We implement industry-standard security measures to protect your data from unauthorized access, alteration, disclosure, or destruction.",
          ),

          const SizedBox(height: 18),

          const _SectionTitle(number: "4", title: "Third-Party Services"),
          const SizedBox(height: 10),
          _InfoCard(
            icon: Icons.analytics_rounded,
            iconColor: const Color(0xFFF59E0B),
            title: "Analytics & Service Tools",
            body:
            "We may use trusted third-party services (such as analytics or crash reporting) to improve performance and reliability. These services may collect limited usage data.",
          ),

          const SizedBox(height: 18),

          // Contact card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF00C853).withOpacity(0.08),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFF00C853).withOpacity(0.18),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00C853).withOpacity(0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.mail_rounded,
                    color: Color(0xFF00C853),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        "Contact Privacy Officer",
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "support@krishibondu.com",
                        style: TextStyle(
                          color: Color(0xFF00C853),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          Center(
            child: Text(
              "Last updated: Oct 28, 2023",
              style: TextStyle(
                fontSize: 12,
                color: Colors.black.withOpacity(0.45),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.gavel_rounded,
                  color: Color(0xFF7C3AED),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                "LEGAL",
                style: TextStyle(
                  letterSpacing: 2,
                  fontWeight: FontWeight.w900,
                  color: Colors.black.withOpacity(0.55),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            "Krishi Bondu Privacy Policy",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "At Krishi Bondu, we take your privacy seriously. This policy outlines how we collect, use, and protect your personal information while you use our AI-powered crop disease identification services.",
            style: TextStyle(
              fontSize: 13.5,
              height: 1.35,
              color: Colors.black.withOpacity(0.62),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String number;
  final String title;

  const _SectionTitle({required this.number, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 26,
          width: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF00C853).withOpacity(0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            number,
            style: const TextStyle(
              color: Color(0xFF00C853),
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String body;

  const _InfoCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w900,
                    color: Colors.black.withOpacity(0.55),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.35,
                    color: Colors.black.withOpacity(0.62),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BulletCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final List<String> bullets;

  const _BulletCard({
    required this.icon,
    required this.iconColor,
    required this.bullets,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          for (final b in bullets)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: iconColor, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      b,
                      style: TextStyle(
                        color: Colors.black.withOpacity(0.62),
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}