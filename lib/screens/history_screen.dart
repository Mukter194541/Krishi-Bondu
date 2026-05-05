import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'ScanScreen/diagnosis_result_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {


  Widget _cropIcon(String label) {
    final l = label.toLowerCase();
    String emoji;

    if (l.startsWith('potato')) {
      emoji = '🥔';
    } else if (l.startsWith('rice')) {
      emoji = '🌾';
    } else if (l.startsWith('tomato')) {
      emoji = '🍅';
    } else {
      emoji = '🌿'; // not_plant or unknown
    }

    return Text(emoji, style: const TextStyle(fontSize: 28));
  }




  String _query = "";
  String _filter = "all"; // all | healthy | diseased

  Future<void> _deleteHistoryDoc(String docId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('scan_history')
        .doc(docId)
        .delete();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _historyStream() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const Stream.empty();

    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('scan_history')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  bool _matchesFilter(Map<String, dynamic> d) {
    final status = (d['status'] ?? '').toString().toLowerCase();
    if (_filter == "all") return true;
    if (_filter == "healthy") return status == "healthy";
    if (_filter == "diseased") return status == "diseased";
    return true;
  }

  bool _matchesQuery(Map<String, dynamic> d) {
    if (_query.trim().isEmpty) return true;
    final q = _query.trim().toLowerCase();

    final title = (d['title'] ?? '').toString().toLowerCase();
    final crop = (d['crop'] ?? '').toString().toLowerCase();
    final locationName = (d['locationName'] ?? '').toString().toLowerCase();

    return title.contains(q) || crop.contains(q) || locationName.contains(q);
  }

  DateTime _toDate(dynamic ts) {
    if (ts is Timestamp) return ts.toDate();
    return DateTime.now();
  }

  String _bucket(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(d).inDays;

    if (diff == 0) return "TODAY";
    if (diff == 1) return "YESTERDAY";
    return "OLDER";
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour;
    final m = dt.minute.toString().padLeft(2, '0');
    final isPm = h >= 12;
    final h12 = ((h + 11) % 12) + 1;
    return "$h12:$m ${isPm ? "PM" : "AM"}";
  }

  ({String text, Color bg, Color fg}) _sevStyle(String s) {
    switch (s.toLowerCase()) {
      case "critical":
        return (
        text: "Critical",
        bg: const Color(0xFFFFE3E3),
        fg: const Color(0xFFD93025)
        );
      case "warning":
        return (
        text: "Warning",
        bg: const Color(0xFFFFE8CC),
        fg: const Color(0xFFB45309)
        );
      case "monitor":
        return (
        text: "Monitor",
        bg: const Color(0xFFFFF3CC),
        fg: const Color(0xFF92400E)
        );
      case "safe":
      default:
        return (
        text: "Safe",
        bg: const Color(0xFFE8F7EE),
        fg: const Color(0xFF0F9D58)
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F7F5),
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: const Text(
          "Scan History",
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            children: [
              // Search
              Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: Color(0xFF2E7D32)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        onChanged: (v) => setState(() => _query = v),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: "Search diseases, crops...",
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Filter chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _chip("All", "all"),
                    const SizedBox(width: 10),
                    _chip("Healthy", "healthy"),
                    const SizedBox(width: 10),
                    _chip("Diseased", "diseased"),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // List
              Expanded(
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: _historyStream(),
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snap.hasError) {
                      return Center(child: Text("Error: ${snap.error}"));
                    }

                    final docs = snap.data?.docs ?? [];

                    final filtered = docs.where((doc) {
                      final d = doc.data();
                      return _matchesFilter(d) && _matchesQuery(d);
                    }).toList();

                    if (filtered.isEmpty) {
                      return const Center(
                        child: Text(
                          "No history yet",
                          style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                      );
                    }

                    final Map<String,
                        List<QueryDocumentSnapshot<Map<String, dynamic>>>>
                    sections = {
                      "TODAY": [],
                      "YESTERDAY": [],
                      "OLDER": [],
                    };

                    for (final doc in filtered) {
                      final d = doc.data();
                      final dt = _toDate(d['createdAt']);
                      sections[_bucket(dt)]!.add(doc);
                    }

                    final order = ["TODAY", "YESTERDAY", "OLDER"];

                    return ListView(
                      children: [
                        for (final key in order)
                          if (sections[key]!.isNotEmpty) ...[
                            Padding(
                              padding: const EdgeInsets.only(
                                  left: 4, top: 6, bottom: 8),
                              child: Text(
                                key,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.0,
                                  color: Color(0xFF2E7D32),
                                ),
                              ),
                            ),
                            ...sections[key]!.map(_historyTile),
                            const SizedBox(height: 8),
                          ],
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String text, String value) {
    final selected = _filter == value;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: () => setState(() => _filter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF00C853) : Colors.white,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: selected ? Colors.white : const Color(0xFF2E7D32),
          ),
        ),
      ),
    );
  }

  Widget _historyTile(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();

    final title = (d['title'] ?? 'Unknown').toString();
    final crop = (d['crop'] ?? '').toString();
    final locationName = (d['locationName'] ?? '').toString();
    final label = (d['label'] ?? '').toString();
    final severity = (d['severity'] ?? 'safe').toString();
    final confidence = (d['confidence'] ?? 0.0);

    final dt = _toDate(d['createdAt']);
    final timeText = _formatTime(dt);

    final sev = _sevStyle(severity);

    final confNum = (confidence is num) ? confidence.toDouble() : 0.0;
    final confPercent = (confNum * 100).round();

    return Dismissible(
      key: ValueKey(doc.id),
      direction: DismissDirection.endToStart, // swipe left only

      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: const Color(0xFFD93025),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(
          Icons.delete_outline,
          color: Colors.white,
          size: 28,
        ),
      ),

      onDismissed: (_) async {
        await _deleteHistoryDoc(doc.id);

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("History deleted")),
        );
      },

      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DiagnosisResultScreen(
                predictedLabel: label,
                confidence: confNum,
              ),
            ),
          );
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              // left icon box
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(child: _cropIcon(label)),
              ),
              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: sev.bg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            sev.text,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: sev.fg,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [crop, locationName]
                          .where((e) => e.trim().isNotEmpty)
                          .join(" • "),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.access_time,
                            size: 16, color: Colors.grey.shade600),
                        const SizedBox(width: 4),
                        Text(
                          timeText,
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Icon(Icons.verified,
                            size: 16, color: Color(0xFF00C853)),
                        const SizedBox(width: 4),
                        Text(
                          "$confPercent%",
                          style: const TextStyle(
                            color: Color(0xFF00C853),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),
              Icon(Icons.chevron_right, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }
}