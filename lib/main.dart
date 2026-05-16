import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dashboard_screen.dart';

void main() => runApp(const QRShieldApp());

class QRShieldApp extends StatelessWidget {
  const QRShieldApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const AuthScreen(),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  bool isLoading = false;
  final TextEditingController email = TextEditingController();
  final TextEditingController pass = TextEditingController();
  final TextEditingController user = TextEditingController();

  final String apiBase = "http://10.0.2.2:5000/auth";//10.0.2.2 is android emulator localhost // flask server running on port 5000

  Future<void> handleAuth() async {
    if (email.text.isEmpty || pass.text.isEmpty) {
      showSnack("Please fill in all fields", Colors.red);
      return;
    }

    setState(() => isLoading = true);
    try {
      final path = isLogin ? "/login" : "/register";
      final response = await http.post(
        Uri.parse("$apiBase$path"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email.text.trim(),
          "password": pass.text.trim(),
          if (!isLogin) "username": user.text.trim(),
        }),
      );

      final resData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (isLogin) {
          // Success -> Dashboard
          if (!mounted) return;
          Navigator.pushReplacement(context, MaterialPageRoute(
            builder: (_) => DashboardScreen(
                token: resData["token"] ?? "",
                username: resData["username"] ?? "User"
            ),
          ));
        } else {
          // Signup Success -> Switch to Login
          showSnack("Account created! Please log in.", Colors.green);
          setState(() => isLogin = true);
        }
      } else if (response.statusCode == 409) {
        showSnack("Email already in use. Please Login.", Colors.orange);
      } else {
        showSnack(resData["message"] ?? "Error occurred", Colors.red);
      }
    } catch (e) {
      showSnack("Cannot connect to server. Is Flask running?", Colors.red);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            children: [
              const Icon(Icons.shield_rounded, size: 100, color: Colors.blue),
              const SizedBox(height: 10),
              Text(isLogin ? "Welcome Back" : "Join QR Shield",
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 30),
              if (!isLogin) TextField(controller: user, decoration: const InputDecoration(labelText: "Username", prefixIcon: Icon(Icons.person))),
              const SizedBox(height: 15),
              TextField(controller: email, decoration: const InputDecoration(labelText: "Email", prefixIcon: Icon(Icons.email))),
              const SizedBox(height: 15),
              TextField(controller: pass, decoration: const InputDecoration(labelText: "Password", prefixIcon: Icon(Icons.lock)), obscureText: true),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity, height: 55,
                child: ElevatedButton(
                  onPressed: isLoading ? null : handleAuth,
                  child: isLoading ? const CircularProgressIndicator() : Text(isLogin ? "LOGIN" : "CREATE ACCOUNT"),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(onPressed: () => setState(() => isLogin = !isLogin),
                  child: Text(isLogin ? "New here? Sign Up" : "Have an account? Login"))
            ],
          ),
        ),
      ),
    );
  }
}