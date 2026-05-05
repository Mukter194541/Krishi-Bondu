import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/plant_disease_model_f32.dart';
import '../Drawer/help_support_screen.dart';
import 'diagnosis_result_screen.dart';
import '../../services/scan_history_service.dart';
import '../../data/disease_content.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _picker = ImagePicker();

  // ✅ normalize01: false => raw 0..255 float (correct for this model)
  final _model = PlantDiseaseModelF32(normalize01: false);

  Uint8List? _imageBytes;
  bool _loadingModel = true;
  bool _predicting = false;

  String? _label;
  double? _confidence;

  @override
  void initState() {
    super.initState();
    _initModel();
  }

  Future<void> _initModel() async {
    try {
      await _model.init();
    } finally {
      if (mounted) setState(() => _loadingModel = false);
    }
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      imageQuality: 90,
      maxWidth: 1600,
    );
    if (file == null) return;

    final bytes = await file.readAsBytes();
    setState(() {
      _imageBytes = bytes;
      _label = null;
      _confidence = null;
    });
  }

  Future<void> _predict() async {
    if (_imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select an image first.")),
      );
      return;
    }

    if (_loadingModel) return;

    setState(() => _predicting = true);

    try {
      final result = await _model.predictSimple(_imageBytes!);

      // ✅ FIXED: Reject non-leaf images
      if (result.label == 'not__plant') {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'No plant is detected.Please upload a clear image of a rice, potato, or tomato leaf.',
              ),
              duration: Duration(seconds: 3),
            ),
          );
        }
        return; // Do NOT save history or navigate
      }

      // ✅ FIXED: Reject low-confidence predictions
      if (result.confidence < 0.40) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'The model is not confident. Please retake the photo in good light.',
              ),
              duration: Duration(seconds: 3),
            ),
          );
        }
        return; // Do NOT save history or navigate
      }

      // ✅ Save history BEFORE navigation
      final content = diseaseDB[result.label];

      final crop = result.label.startsWith("tomato___")
          ? "Tomato"
          : result.label.startsWith("potato___")
          ? "Potato"
          : result.label.startsWith("rice___")
          ? "Rice"
          : "Crop";

      final status =
      result.label.endsWith("___healthy") ? "healthy" : "diseased";

      String severity;
      if (status == "healthy") {
        severity = "safe";
      } else if (result.confidence >= 0.90) {
        severity = "critical";
      } else if (result.confidence >= 0.75) {
        severity = "warning";
      } else {
        severity = "monitor";
      }

      await ScanHistoryService().addScan(
        label: result.label,
        title: content?.title ?? result.label,
        status: status,
        severity: severity,
        confidence: result.confidence, // 0..1
        crop: crop,
      );

      if (!mounted) return;
      setState(() {
        _label = result.label;
        _confidence = result.confidence;
      });

      // ✅ Open diagnosis page
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DiagnosisResultScreen(
            imageBytes: _imageBytes!,
            predictedLabel: result.label,
            confidence: result.confidence,
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Prediction failed: $e")),
      );
    } finally {
      if (mounted) setState(() => _predicting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final disabled = _loadingModel || _predicting;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F7F5),
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: const Text(
          "Scanner",
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HelpSupportScreen()),
              );
            },
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Identify Crop Disease",
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              Text(
                "Snap a photo or upload an image of the affected leaf. Our ML model will analyze it instantly.",
                style: TextStyle(
                    fontSize: 15, color: Colors.black.withOpacity(0.6)),
              ),
              const SizedBox(height: 18),

              // Upload box
              GestureDetector(
                onTap: disabled ? null : () => _pick(ImageSource.gallery),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7F7E8),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: const Color(0xFF86E58A),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        height: 62,
                        width: 62,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add_a_photo_rounded,
                          color: Color(0xFF00C853),
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        "Upload Leaf Photo",
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Tap here to capture or select an\nimage from your gallery.",
                        textAlign: TextAlign.center,
                        style:
                        TextStyle(color: Colors.black.withOpacity(0.6)),
                      ),

                      if (_imageBytes != null) ...[
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.memory(
                            _imageBytes!,
                            height: 180,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],

                      if (_loadingModel) ...[
                        const SizedBox(height: 12),
                        const Text(
                          "Loading AI model...",
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Camera / Gallery cards
              Row(
                children: [
                  Expanded(
                    child: _ActionCard(
                      icon: Icons.camera_alt,
                      title: "Camera",
                      onTap:
                      disabled ? null : () => _pick(ImageSource.camera),
                      iconColor: const Color(0xFF00C853),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ActionCard(
                      icon: Icons.photo_library_rounded,
                      title: "Gallery",
                      onTap:
                      disabled ? null : () => _pick(ImageSource.gallery),
                      iconColor: const Color(0xFF2F6BFF),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              const Text(
                "Tips for best results",
                style:
                TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),

              const _TipTile(
                title: "Good Lighting",
                subtitle:
                "Ensure the leaf is well-lit and in focus. Avoid blurry images for better accuracy.",
                icon: Icons.wb_sunny_outlined,
              ),

              const SizedBox(height: 18),

              // Predict button
              SizedBox(
                width: double.infinity,
                height: 62,
                child: ElevatedButton(
                  onPressed: disabled ? null : _predict,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A7A54),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    elevation: 0,
                  ),
                  child: _predicting
                      ? const SizedBox(
                    height: 24,
                    width: 24,
                    child:
                    CircularProgressIndicator(strokeWidth: 3),
                  )
                      : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search),
                      SizedBox(width: 10),
                      Text(
                        "Predict Disease",
                        style: TextStyle(
                            fontSize: 15 ,
                            fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;
  final Color iconColor;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.onTap,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        height: 92,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE1E8E1)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor),
            ),
            const SizedBox(height: 8),
            Text(title,
                style: const TextStyle(fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }
}

class _TipTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _TipTile({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE1E8E1)),
      ),
      child: Row(
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: const Color(0xFF00E676).withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF00C853)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style:
                  TextStyle(color: Colors.black.withOpacity(0.6)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}