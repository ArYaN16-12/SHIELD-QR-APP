import 'package:flutter/material.dart';
import 'scanner_screen.dart';
import 'history_screen.dart';
import 'analytics_screen.dart';
import 'report_screen.dart';
import 'main.dart'; // Import this to navigate back to AuthScreen

class DashboardScreen extends StatefulWidget {
  final String token;
  final String username;

  const DashboardScreen({
    super.key,
    required this.token,
    required this.username,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {

  /// LOGOUT LOGIC

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), // Close dialog
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              // 1. Close the dialog
              Navigator.pop(context);
              // 2. Clear stack and go to AuthScreen
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const AuthScreen()),
                    (route) => false, // This removes all previous screens
              );
            },
            child: const Text("Logout", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  /// MENU CARD WIDGET
  Widget menuCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 4,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: Column(
        children: [
          /// HEADER
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 60, left: 22, right: 22, bottom: 30),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Colors.blue, Colors.indigo]),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, color: Colors.blue, size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Welcome Back",
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      Text(
                        widget.username,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                // Updated Logout Button
                IconButton(
                  onPressed: _handleLogout,
                  icon: const Icon(Icons.logout, color: Colors.white),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          /// GRID MENU
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.all(18),
              crossAxisCount: 2,
              crossAxisSpacing: 18,
              mainAxisSpacing: 18,
              children: [
                menuCard("Scanner", Icons.qr_code_scanner, Colors.blue, () {
                  Navigator.push(context, MaterialPageRoute(
                    builder: (_) => ScannerScreen(token: widget.token),
                  ));
                }),
                menuCard("History", Icons.history, Colors.orange, () {
                  Navigator.push(context, MaterialPageRoute(
                    builder: (_) => HistoryScreen(token: widget.token),
                  ));
                }),
                menuCard("Analytics", Icons.analytics, Colors.indigo, () {
                  Navigator.push(context, MaterialPageRoute(
                    builder: (_) => AnalyticsScreen(token: widget.token),
                  ));
                }),
                menuCard("Report", Icons.report, Colors.red, () {
                  Navigator.push(context, MaterialPageRoute(
                    builder: (_) => ReportScreen(token: widget.token),
                  ));
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}