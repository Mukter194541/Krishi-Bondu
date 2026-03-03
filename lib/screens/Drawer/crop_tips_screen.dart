import 'package:flutter/material.dart';

class CropTipsScreen extends StatelessWidget {
  const CropTipsScreen({super.key});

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
          "Crop Tips",
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
        children: [
          Text(
            "Improve your yield with these essential farming practices tailored for your crops.",
            style: TextStyle(
              fontSize: 14,
              color: Colors.black.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 18),

          _TipCard(
            stripeColor: const Color(0xFF3B82F6), // blue
            iconBg: const Color(0xFF3B82F6).withOpacity(0.12),
            icon: Icons.water_drop_rounded,
            title: "Watering",
            description:
            "Water early morning or late afternoon to reduce evaporation. Ensure deep watering to encourage root growth.",
          ),
          _TipCard(
            stripeColor: const Color(0xFFF59E0B), // orange
            iconBg: const Color(0xFFF59E0B).withOpacity(0.12),
            icon: Icons.grass_rounded,
            title: "Soil Health",
            description:
            "Use compost and rotate crops to keep soil nutrients balanced. Test soil pH levels seasonally for optimal growth.",
          ),
          _TipCard(
            stripeColor: const Color(0xFFEF4444), // red
            iconBg: const Color(0xFFEF4444).withOpacity(0.12),
            icon: Icons.bug_report_rounded,
            title: "Disease Prevention",
            description:
            "Remove infected leaves immediately and avoid overhead watering when possible to prevent fungal spread.",
          ),
          _TipCard(
            stripeColor: const Color(0xFF22C55E), // green
            iconBg: const Color(0xFF22C55E).withOpacity(0.12),
            icon: Icons.shield_rounded,
            title: "Pest Control",
            description:
            "Inspect plants regularly for pests. Use natural predators like ladybugs or organic neem oil sprays before chemicals.",
          ),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final Color stripeColor;
  final Color iconBg;
  final IconData icon;
  final String title;
  final String description;

  const _TipCard({
    required this.stripeColor,
    required this.iconBg,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
      child: Row(
        children: [
          // left stripe
          Container(
            width: 5,
            height: 120,
            decoration: BoxDecoration(
              color: stripeColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                bottomLeft: Radius.circular(18),
              ),
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // icon box
                  Container(
                    height: 44,
                    width: 44,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: stripeColor),
                  ),
                  const SizedBox(width: 14),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          description,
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
            ),
          ),
        ],
      ),
    );
  }
}