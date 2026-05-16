import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ReportScreen extends StatefulWidget {
  final String token;
  final String? initialUrl;

  const ReportScreen({super.key, required this.token, this.initialUrl});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _urlController = TextEditingController();
  final _descController = TextEditingController();
  String _selectedThreat = 'Phishing';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialUrl != null) _urlController.text = widget.initialUrl!;
  }

  Future<void> submitReport() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.post(
        Uri.parse("http://10.0.2.2:5000/scan/report"),
        headers: {
          "Authorization": "Bearer ${widget.token}",
          "Content-Type": "application/json"
        },
        body: jsonEncode({
          "qr_content": _urlController.text,
          "threat_type": _selectedThreat,
          "description": _descController.text,
        }),
      );

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Report submitted successfully!"), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      } else {
        throw Exception("Failed to submit");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error submitting report"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Report Threat"),
        backgroundColor: Colors.redAccent,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Help the community by reporting malicious links.",
                    style: TextStyle(fontSize: 16, color: Colors.grey)),
                const SizedBox(height: 25),
                TextFormField(
                  controller: _urlController,
                  decoration: const InputDecoration(
                    labelText: "Suspicious URL/Content",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.link),
                  ),
                  validator: (v) => v!.isEmpty ? "Please enter the content" : null,
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  value: _selectedThreat,
                  decoration: const InputDecoration(
                    labelText: "Threat Category",
                    border: OutlineInputBorder(),
                  ),
                  items: ["Phishing", "Malware", "Scam", "Inappropriate"]
                      .map((label) => DropdownMenuItem(value: label, child: Text(label)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedThreat = v!),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _descController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: "Details (Optional)",
                    border: OutlineInputBorder(),
                    hintText: "Where did you find this QR code?",
                  ),
                ),
                const SizedBox(height: 30),
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    if (_formKey.currentState!.validate()) submitReport();
                  },
                  child: const Text("SUBMIT REPORT", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}