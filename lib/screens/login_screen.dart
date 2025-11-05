import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _remember = true;

  static const Color _brandGreen = Color(0xFF3EA247);

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28.0),
          child: Column(
            children: [
              const SizedBox(height: 28),
              Image.asset('assets/full_logo.jpg', width: 180, height: 80, fit: BoxFit.contain),
              const SizedBox(height: 18),

              Text('Login', style: TextStyle(color: _brandGreen, fontSize: 32, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              const Text('Welcome back !', style: TextStyle(color: Colors.black54, fontSize: 16)),

              const SizedBox(height: 22),

              // Email field
              Align(alignment: Alignment.centerLeft, child: RichText(text: const TextSpan(text: 'Email Address', style: TextStyle(color: Colors.black87), children: [TextSpan(text: '*', style: TextStyle(color: Colors.red))]),)),
              const SizedBox(height: 6),
              TextField(
                controller: _emailCtrl,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),

              const SizedBox(height: 12),

              Align(alignment: Alignment.centerLeft, child: RichText(text: const TextSpan(text: 'Password', style: TextStyle(color: Colors.black87), children: [TextSpan(text: '*', style: TextStyle(color: Colors.red))]),)),
              const SizedBox(height: 6),
              TextField(
                controller: _passCtrl,
                obscureText: _obscure,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),

              const SizedBox(height: 10),
              Row(
                children: [
                  Checkbox(value: _remember, onChanged: (v) => setState(() => _remember = v ?? true), activeColor: _brandGreen),
                  const SizedBox(width: 6),
                  const Text('Remember me'),
                  const Spacer(),
                  TextButton(onPressed: () {/* TODO: forgot */}, child: const Text('Forgot the password ?')),
                ],
              ),

              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: _brandGreen, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                  onPressed: () async {
                    // call login API
                    final email = _emailCtrl.text.trim();
                    final pass = _passCtrl.text;
                    if (email.isEmpty || pass.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter email and password')));
                      return;
                    }
                    try {
                      final uri = Uri.parse('https://southeastasiaagriculture.com/api/v1/login.php');
                      final resp = await http.post(uri, body: {'email': email, 'password': pass});
                      final json = resp.body.isNotEmpty ? jsonDecode(resp.body) : null;
                      if (resp.statusCode == 200 && json is Map && json['status'] == 'success') {
                        // save token and user json if present
                        final user = json['user'];
                        if (user is Map) {
                          if (user['token'] != null) await AuthService.setToken(user['token'].toString());
                          await AuthService.setUserJson(jsonEncode(user));
                        }
                        await AuthService.setLoggedIn(true);
                        if (!mounted) return;
                        Navigator.of(context).pushReplacementNamed('/home');
                      } else {
                        String msg = 'Login failed';
                        if (json is Map && json['message'] != null) msg = json['message'].toString();
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Network error: ${e.toString()}')));
                    }
                  },
                  child: const Text('Login', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ),

              const SizedBox(height: 14),
              GestureDetector(
                onTap: () => Navigator.of(context).pushReplacementNamed('/register'),
                child: const Text("don't have an account ?  ", style: TextStyle(color: Colors.black54)),
              ),
              TextButton(onPressed: () => Navigator.of(context).pushReplacementNamed('/register'), child: const Text('Sign Up', style: TextStyle(color: Colors.amber))),
            ],
          ),
        ),
      ),
    );
  }
}
