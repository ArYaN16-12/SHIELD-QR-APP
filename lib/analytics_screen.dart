import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AnalyticsScreen extends StatefulWidget {
  final String token;
  const AnalyticsScreen({super.key, required this.token});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  Map<String, dynamic> stats = {"total": 0, "safe": 0, "risky": 0};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchAnalytics();
  }

  Future<void> fetchAnalytics() async {
    final url = Uri.parse("http://10.0.2.2:5000/scan/analytics");
    try {
      final response = await http.get(
        url,
        headers: {
          "Authorization": "Bearer ${widget.token}",
          "Content-Type": "application/json",
        },
      );
      if (response.statusCode == 200) {
        setState(() {
          stats = jsonDecode(response.body);
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("Analytics Error: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Prevent Division by Zero
    double safetyPercent = stats['total'] == 0
        ? 100.0
        : (stats['safe'] / stats['total']) * 100;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Safety Analytics"),
        centerTitle: true,
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.blueAccent))
          : RefreshIndicator(
        onRefresh: fetchAnalytics,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 20),

              /// --- PROGRESS CHART ---
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 220,
                    height: 220,
                    child: CircularProgressIndicator(
                      value: safetyPercent / 100,
                      strokeWidth: 15,
                      backgroundColor: Colors.white10,
                      color: safetyPercent > 70 ? Colors.greenAccent : Colors.orangeAccent,
                    ),
                  ),
                  Column(
                    children: [
                      Text(
                        "${safetyPercent.toStringAsFixed(1)}%",
                        style: const TextStyle(
                            fontSize: 42,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                      const Text(
                        "Safety Score",
                        style: TextStyle(color: Colors.white54, fontSize: 16),
                      ),
                    ],
                  )
                ],
              ),

              const SizedBox(height: 50),

              /// --- STAT CARDS ---
              _statCard("Total Scans", stats['total'].toString(), Icons.qr_code, Colors.blue),
              _statCard("Safe Links", stats['safe'].toString(), Icons.verified, Colors.greenAccent),
              _statCard("Threats Blocked", stats['risky'].toString(), Icons.gpp_bad, Colors.redAccent),

              const SizedBox(height: 20),
              const Text(
                "Data updates in real-time",
                style: TextStyle(color: Colors.white24, fontSize: 12),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xff1a1a1a),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: ListTile(
        leading: Icon(icon, color: color, size: 30),
        title: Text(title, style: const TextStyle(color: Colors.white70)),
        trailing: Text(
          value,
          style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white
          ),
        ),
      ),
    );
  }
}