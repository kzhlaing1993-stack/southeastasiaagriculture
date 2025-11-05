import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _telCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  static const Color _brandGreen = Color(0xFF3EA247);

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _telCtrl.dispose();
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

              Text('Register', style: TextStyle(color: _brandGreen, fontSize: 32, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              const Text('Welcome !', style: TextStyle(color: Colors.black54, fontSize: 16)),

              const SizedBox(height: 22),

              Align(alignment: Alignment.centerLeft, child: RichText(text: const TextSpan(text: 'Full Name', style: TextStyle(color: Colors.black87), children: [TextSpan(text: '*', style: TextStyle(color: Colors.red))]),)),
              const SizedBox(height: 6),
              TextField(
                controller: _nameCtrl,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),

              const SizedBox(height: 12),

              Align(alignment: Alignment.centerLeft, child: RichText(text: const TextSpan(text: 'Phone', style: TextStyle(color: Colors.black87), children: [TextSpan(text: '*', style: TextStyle(color: Colors.red))]),)),
              const SizedBox(height: 6),
              TextField(
                controller: _telCtrl,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),

              const SizedBox(height: 12),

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

              const SizedBox(height: 12),

              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: _brandGreen, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                  onPressed: _loading
                      ? null
                      : () async {
                          // basic validation
                          final name = _nameCtrl.text.trim();
                          final email = _emailCtrl.text.trim();
                          final tel = _telCtrl.text.trim();
                          final pass = _passCtrl.text;
                          setState(() {
                            _error = null;
                          });
                          if (name.isEmpty || email.isEmpty || tel.isEmpty || pass.length < 6) {
                            setState(() {
                              _error = 'Please provide name, email, phone and a password (min 6 chars).';
                            });
                            return;
                          }

                          setState(() => _loading = true);
                          try {
                            final uri = Uri.parse('https://southeastasiaagriculture.com/api/v1/register.php');
                            final resp = await http.post(uri, body: {
                              'name': name,
                              'email': email,
                              'tel': tel,
                              'password': pass,
                            });
                            final code = resp.statusCode;
                            final body = resp.body;
                            final json = body.isNotEmpty ? jsonDecode(body) : null;
                            if (code == 201 || (json is Map && json['status'] == 'success')) {
                              // store token/user if returned
                              if (json is Map) {
                                final user = json['user'] ?? json['data'] ?? null;
                                if (user is Map) {
                                  if (user['token'] != null) await AuthService.setToken(user['token'].toString());
                                  await AuthService.setUserJson(jsonEncode(user));
                                } else if (json['token'] != null) {
                                  await AuthService.setToken(json['token'].toString());
                                }
                              }
                              await AuthService.setLoggedIn(true);
                              if (!mounted) return;
                              Navigator.of(context).pushReplacementNamed('/home');
                            } else {
                              String msg = 'Registration failed';
                              if (json is Map) {
                                if (json['message'] != null) msg = json['message'].toString();
                                else if (json['errors'] != null) msg = (json['errors'] is List) ? (json['errors'] as List).join('\n') : json['errors'].toString();
                              }
                              setState(() => _error = msg);
                            }
                          } catch (e) {
                            setState(() => _error = 'Network error: ${e.toString()}');
                          } finally {
                            if (mounted) setState(() => _loading = false);
                          }
                        },
                  child: _loading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Sign Up', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ),

              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],

              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Already have an account ? ', style: TextStyle(color: Colors.black54)),
                  GestureDetector(onTap: () => Navigator.of(context).pushReplacementNamed('/login'), child: const Text('Login', style: TextStyle(color: Colors.amber))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
