import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';

class ScannerScreen extends StatefulWidget {
  final String token;
  const ScannerScreen({super.key, required this.token});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> with SingleTickerProviderStateMixin {
  final MobileScannerController controller = MobileScannerController();
  final TextEditingController urlInputController = TextEditingController();
  late AnimationController _animationController;
  bool isScanned = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    controller.dispose();
    urlInputController.dispose();
    super.dispose();
  }
  /// API COMMUNICATION
  Future<void> sendToBackend(String data) async {
    // Note: If using real device, change 10.0.2.2 to your Laptop IP
    final url = Uri.parse("http://10.0.2.2:5000/scan/qr");
    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer ${widget.token}",
        },
        body: jsonEncode({"qr_data": data}),
      );

      if (response.statusCode == 200) {
        showResult(jsonDecode(response.body));
      } else {
        _showError("Server error: ${response.statusCode}");
      }
    } catch (e) {
      _showError("Connection failed. Check server status.");
    }
  }
  /// MANUAL URL SCAN DIALOG
  void _openManualScanDialog() {
    showDialog(
      context: context,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: AlertDialog(
          backgroundColor: const Color(0xff1a1a1a),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          title: const Text("Manual URL Scan", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          content: TextField(
            controller: urlInputController,
            autofocus: true,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: "Paste link here...",
              hintStyle: const TextStyle(color: Colors.white38),
              suffixIcon: IconButton(
                icon: const Icon(Icons.content_paste_rounded, color: Colors.blueAccent),
                onPressed: () async {
                  ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
                  if (data != null) {
                    setState(() => urlInputController.text = data.text ?? "");
                  }
                },
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: Colors.white54)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
              onPressed: () {
                if (urlInputController.text.isNotEmpty) {
                  Navigator.pop(context);
                  controller.stop();
                  setState(() => isScanned = true);
                  sendToBackend(urlInputController.text.trim());
                  urlInputController.clear();
                }
              },
              child: const Text("Analyze"),
            ),
          ],
        ),
      ),
    );
  }
  /// DYNAMIC RESULT BOTTOM SHEET
  void showResult(Map<String, dynamic> data) {
    final String level = data['risk_level'] ?? "Safe";
    final int score = data['risk_score'] ?? 0;
    final List reasons = data['reasons'] ?? [];
    final Map? tip = data['tip'];

    Color statusColor = Colors.greenAccent;
    if (level == "Medium" || level == "Low") statusColor = Colors.orangeAccent;
    if (level == "High" || level == "Critical") statusColor = Colors.redAccent;

    showModalBottomSheet(
      context: context,
      isDismissible: false,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 30),
          decoration: BoxDecoration(
            color: const Color(0xff121212).withAlpha(240),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
            border: Border.all(color: statusColor.withAlpha(50), width: 1),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10))),
                const SizedBox(height: 25),

                // Animated Score Circle
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 90, height: 90,
                      child: CircularProgressIndicator(value: score / 100, strokeWidth: 8, color: statusColor, backgroundColor: Colors.white10),
                    ),
                    Text("$score", style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
                const SizedBox(height: 10),
                Text(level.toUpperCase(), style: TextStyle(color: statusColor, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 2)),
                const SizedBox(height: 20),

                // --- Analysis Reasons List ---
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text("DETAILED ANALYSIS", style: TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 10),
                ...reasons.map((r) => _buildReasonTile(r.toString())),

                const SizedBox(height: 20),

                //Educational Tip Section
                if (tip != null) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blueAccent.withAlpha(20),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.blueAccent.withAlpha(50)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.lightbulb_outline, color: Colors.blueAccent, size: 20),
                            const SizedBox(width: 8),
                            Text(tip['title'] ?? "Safety Tip", style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(tip['content'] ?? "", style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4)),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 30),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: const BorderSide(color: Colors.white10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                        onPressed: () {
                          Navigator.pop(context); // Close Result
                          Navigator.pop(context); // Exit Screen
                        },
                        child: const Text("Exit", style: TextStyle(color: Colors.white)),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: statusColor,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          setState(() => isScanned = false);
                          controller.start();
                        },
                        child: const Text("Scan Next", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReasonTile(String text) {
    bool isPositive = text.contains("✅") || text.contains("Secure");
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(color: Colors.white.withAlpha(8), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(
            isPositive ? Icons.check_circle_outline : Icons.error_outline,
            color: isPositive ? Colors.greenAccent : Colors.orangeAccent,
            size: 18,
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 13))),
        ],
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
    setState(() => isScanned = false);
    controller.start();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("SHIELD SCANNER", style: TextStyle(letterSpacing: 2, fontSize: 14, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openManualScanDialog,
        backgroundColor: Colors.white,
        icon: const Icon(Icons.add_link, color: Colors.black),
        label: const Text("MANUAL URL", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: controller,
            onDetect: (capture) {
              if (isScanned) return;
              final code = capture.barcodes.first.rawValue;
              if (code != null) {
                setState(() => isScanned = true);
                controller.stop();
                sendToBackend(code);
              }
            },
          ),
          _buildScannerOverlay(),
        ],
      ),
    );
  }

  Widget _buildScannerOverlay() {
    return Stack(
      children: [
        Center(
          child: Container(
            width: 260, height: 260,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white24, width: 2),
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),
        Center(
          child: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, -130 + (260 * _animationController.value)),
                child: Container(
                  width: 240, height: 2,
                  decoration: BoxDecoration(
                    boxShadow: [BoxShadow(color: Colors.blueAccent.withAlpha(150), blurRadius: 10, spreadRadius: 2)],
                    gradient: const LinearGradient(colors: [Colors.transparent, Colors.blueAccent, Colors.transparent]),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}