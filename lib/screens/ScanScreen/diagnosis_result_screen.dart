import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../data/disease_content.dart';
import 'scan_screen.dart';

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

  @override
  Widget build(BuildContext context) {
    final content =
        diseaseDB[predictedLabel] ??
            DiseaseContent(
              label: predictedLabel,
              title: predictedLabel,
              scientificName: "",
              description: "No content added yet.",
              severity01: 0.5,
              treatments: const [],
              prevention: const [],
            );

    final confPercent = (confidence * 100).toStringAsFixed(0);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F7F5),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Diagnosis Result",
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            // IMAGE CARD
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

            Text(
              content.title,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              content.scientificName,
              style: const TextStyle(
                fontStyle: FontStyle.italic,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "Confidence: $confPercent%",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // DESCRIPTION
            _sectionTitle("Description"),
            const SizedBox(height: 6),
            Text(content.description),

            const SizedBox(height: 20),

            // TREATMENT
            _sectionTitle("Treatment Suggestions"),
            const SizedBox(height: 6),
            ...content.treatments.map((t) =>
                ListTile(
                  leading: const Icon(Icons.check_circle, color: Colors.green),
                  title: Text(t.title),
                  subtitle: Text(t.detail),
                )
            ),

            const SizedBox(height: 20),

            // PREVENTION
            _sectionTitle("Prevention Tips"),
            const SizedBox(height: 6),
            ...content.prevention.map((p) =>
                ListTile(
                  leading: const Icon(Icons.shield, color: Colors.green),
                  title: Text(p),
                )
            ),

            const SizedBox(height: 30),

            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ScanScreen()),
                );
              },
              icon: const Icon(
                Icons.document_scanner_outlined,
                size: 18,
              ),
              label: const Text(
                "Scan Again",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B5E20), // dark green
                foregroundColor: Colors.white,
                elevation: 6,
                shadowColor: Colors.black26,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 14,
                ),
                shape: const StadiumBorder(), // capsule shape
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}