import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../data/disease_content.dart';

class DiagnosisResultScreen extends StatelessWidget {
  final Uint8List? imageBytes;
  final String predictedLabel;
  final double confidence;

  const DiagnosisResultScreen({
    super.key,
    this.imageBytes,
    required this.predictedLabel,
    required this.confidence,
  });

  // ✅ Split "tomato___late_blight" into ("Tomato", "Late Blight")
  //    Split "tomato___healthy"     into ("Tomato", "Healthy")
  ({String crop, String disease}) _parseLabel(String label) {
    final parts = label.split('___');
    if (parts.length == 2) {
      final crop = _capitalize(parts[0]);
      final disease = _capitalize(parts[1].replaceAll('_', ' '));
      return (crop: crop, disease: disease);
    }
    return (crop: '', disease: _capitalize(label.replaceAll('_', ' ')));
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  bool get _isHealthy => predictedLabel.endsWith('___healthy');

  @override
  Widget build(BuildContext context) {
    final parsed = _parseLabel(predictedLabel);

    // ✅ Fallback uses the nicely formatted name instead of raw label
    final content = diseaseDB[predictedLabel] ??
        DiseaseContent(
          label: predictedLabel,
          title: parsed.disease,
          scientificName: '',
          description: 'No content added yet for this disease.',
          severity01: 0.5,
          treatments: const [],
          prevention: const [],
        );

    final confPercent = (confidence * 100).toStringAsFixed(0);

    // Confidence badge colour: green ≥ 85%, amber ≥ 60%, red otherwise
    final Color confColor = confidence >= 0.85
        ? const Color(0xFF1B5E20)
        : confidence >= 0.60
        ? const Color(0xFFF57F17)
        : const Color(0xFFB71C1C);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F7F5),
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: const Text(
          'Diagnosis Result',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── IMAGE ────────────────────────────────────────────────────────
            if (imageBytes != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.memory(
                  imageBytes!,
                  height: 260,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

            const SizedBox(height: 20),

            // ── CROP + DISEASE BADGE ROW ──────────────────────────────────
            if (parsed.crop.isNotEmpty)
              Row(
                children: [
                  _Badge(
                    label: parsed.crop,
                    color: const Color(0xFF1B5E20),
                    icon: Icons.grass,
                  ),
                  const SizedBox(width: 8),
                  _Badge(
                    label: _isHealthy ? 'Healthy' : 'Diseased',
                    color: _isHealthy
                        ? const Color(0xFF2E7D32)
                        : const Color(0xFFC62828),
                    icon: _isHealthy
                        ? Icons.check_circle_outline
                        : Icons.warning_amber_rounded,
                  ),
                ],
              ),

            const SizedBox(height: 12),

            // ── TITLE ─────────────────────────────────────────────────────
            Text(
              content.title,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
              ),
            ),

            const SizedBox(height: 4),

            if (content.scientificName.isNotEmpty)
              Text(
                content.scientificName,
                style: const TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.grey,
                ),
              ),

            const SizedBox(height: 12),

            // ── CONFIDENCE BADGE ──────────────────────────────────────────
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: confColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: confColor.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.analytics_outlined, size: 18, color: confColor),
                  const SizedBox(width: 8),
                  Text(
                    'Confidence: $confPercent%',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: confColor,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── DESCRIPTION ───────────────────────────────────────────────
            _SectionTitle(title: 'Description'),
            const SizedBox(height: 6),
            Text(
              content.description,
              style: TextStyle(
                color: Colors.black.withOpacity(0.75),
                height: 1.5,
              ),
            ),

            // ── TREATMENTS ────────────────────────────────────────────────
            if (content.treatments.isNotEmpty) ...[
              const SizedBox(height: 24),
              _SectionTitle(title: 'Treatment Suggestions'),
              const SizedBox(height: 6),
              ...content.treatments.map(
                    (t) => _InfoTile(
                  icon: Icons.check_circle,
                  iconColor: const Color(0xFF2E7D32),
                  title: t.title,
                  subtitle: t.detail,
                ),
              ),
            ],

            // ── PREVENTION ────────────────────────────────────────────────
            if (content.prevention.isNotEmpty) ...[
              const SizedBox(height: 24),
              _SectionTitle(title: 'Prevention Tips'),
              const SizedBox(height: 6),
              ...content.prevention.map(
                    (p) => _InfoTile(
                  icon: Icons.shield,
                  iconColor: const Color(0xFF1565C0),
                  title: p,
                ),
              ),
            ],

            const SizedBox(height: 32),

            // ── SCAN AGAIN BUTTON ─────────────────────────────────────────
            // ✅ FIXED: popUntil ScanScreen route instead of pushing a new one
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                icon: const Icon(Icons.document_scanner_outlined, size: 18),
                label: const Text(
                  'Scan Again',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  foregroundColor: Colors.white,
                  elevation: 4,
                  shadowColor: Colors.black26,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ── Helpers ────────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;

  const _Badge({
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;

  const _InfoTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      color: Colors.black.withOpacity(0.6),
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}