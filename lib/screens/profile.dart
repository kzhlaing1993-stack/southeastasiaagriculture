import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_html/flutter_html.dart';

import '../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _editing = false;
  static const Color _brandGreen = Color(0xFF3EA247);

  // Local mock user data; replace with real user model / provider when available
  String _name = 'John Doe';
  String _phone = '+1 555 123 4567';
  String _email = 'john.doe@example.com';

  // controllers for editing
  late TextEditingController _nameCtl;
  late TextEditingController _phoneCtl;
  late TextEditingController _emailCtl;

  @override
  void initState() {
    super.initState();
    _nameCtl = TextEditingController(text: _name);
    _phoneCtl = TextEditingController(text: _phone);
    _emailCtl = TextEditingController(text: _email);
    _loadUserFromApi();
  }

  bool _loadingUser = false;
  String? _loadError;

  Future<void> _loadUserFromApi() async {
    setState(() {
      _loadingUser = true;
      _loadError = null;
    });
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        // try to read cached user json
        final uj = await AuthService.getUserJson();
        if (uj != null) {
          final m = jsonDecode(uj);
          _applyUserMap(m);
        }
        return;
      }

      final uri = Uri.parse('https://southeastasiaagriculture.com/api/v1/get_user.php');
      final resp = await http.post(uri, body: {'token': token});
      if (resp.statusCode == 200) {
        final j = resp.body.isNotEmpty ? jsonDecode(resp.body) : null;
        if (j is Map && j['status'] == 'success' && j['user'] is Map) {
          final user = j['user'] as Map;
          await AuthService.setUserJson(jsonEncode(user));
          _applyUserMap(user);
        } else {
          _loadError = (j is Map && j['message'] != null) ? j['message'].toString() : 'Failed to load user';
        }
      } else {
        _loadError = 'Server error: ${resp.statusCode}';
      }
    } catch (e) {
      _loadError = e.toString();
    } finally {
      if (mounted) setState(() => _loadingUser = false);
    }
  }

  void _applyUserMap(Map m) {
    setState(() {
      _name = (m['name'] ?? _name).toString();
      _phone = (m['tel'] ?? m['phone'] ?? _phone).toString();
      _email = (m['email'] ?? _email).toString();
      _nameCtl.text = _name;
      _phoneCtl.text = _phone;
      _emailCtl.text = _email;
    });
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    _phoneCtl.dispose();
    _emailCtl.dispose();
    super.dispose();
  }

  void _startEdit() {
    setState(() => _editing = true);
  }

  void _saveProfile() {
    setState(() {
      // Email cannot be changed here; only update name and phone
      _name = _nameCtl.text.trim();
      _phone = _phoneCtl.text.trim();
      _editing = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile saved')));
  }

  void _cancelEdit() {
    setState(() {
      _nameCtl.text = _name;
      _phoneCtl.text = _phone;
      _emailCtl.text = _email;
      _editing = false;
    });
  }

  void _showPolicy(String title, String content) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        titlePadding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
        contentPadding: const EdgeInsets.fromLTRB(20, 6, 20, 18),
        title: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black)),
  content: SingleChildScrollView(child: Html(data: content)),
        actions: [
          TextButton(
            style: TextButton.styleFrom(foregroundColor: _brandGreen),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          )
        ],
      ),
    );
  }

  Future<void> _showPolicyFromApi(String endpoint, String title) async {
    final uri = Uri.parse('https://southeastasiaagriculture.com/api/v1/$endpoint');
    // show loading dialog
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const AlertDialog(
        content: SizedBox(height: 80, child: Center(child: CircularProgressIndicator())),
      ),
    );

    try {
      final resp = await http.get(uri).timeout(const Duration(seconds: 8));
      Navigator.of(context).pop(); // dismiss loading

      if (resp.statusCode == 200) {
        final j = resp.body.isNotEmpty ? jsonDecode(resp.body) : null;
        String content = '';
        if (j is Map) {
          if (j['status'] == 'success' && j['content'] != null) content = j['content'].toString();
          else if (j['content'] != null) content = j['content'].toString();
        }
        if (content.isEmpty) content = 'No content available.';
        _showPolicy(title, content);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Server error: ${resp.statusCode}')));
      }
    } catch (e) {
      // ensure loading dialog is dismissed
      try {
        if (Navigator.canPop(context)) Navigator.of(context).pop();
      } catch (_) {}
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load content: ${e.toString()}')));
    }
  }

  void _showChangePasswordDialog() {
  final _oldCtl = TextEditingController();
  final _newCtl = TextEditingController();
  final _confirmCtl = TextEditingController();
  bool _loading = false;
  String? _err;
  bool _oldObscure = true;
  bool _newObscure = true;
  bool _confirmObscure = true;

    showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setSt) {
          bool _dismissed = false;
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            title: Text('Change Password', style: TextStyle(color: _brandGreen, fontWeight: FontWeight.w700)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _oldCtl,
                    obscureText: _oldObscure,
                    decoration: InputDecoration(
                      labelText: 'Current password',
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      suffixIcon: IconButton(
                        icon: Icon(_oldObscure ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setSt(() => _oldObscure = !_oldObscure),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _newCtl,
                    obscureText: _newObscure,
                    decoration: InputDecoration(
                      labelText: 'New password',
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      suffixIcon: IconButton(
                        icon: Icon(_newObscure ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setSt(() => _newObscure = !_newObscure),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _confirmCtl,
                    obscureText: _confirmObscure,
                    decoration: InputDecoration(
                      labelText: 'Confirm new password',
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      suffixIcon: IconButton(
                        icon: Icon(_confirmObscure ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setSt(() => _confirmObscure = !_confirmObscure),
                      ),
                    ),
                  ),
                  if (_err != null) Padding(padding: const EdgeInsets.only(top: 8.0), child: Text(_err!, style: const TextStyle(color: Colors.red))),
                ],
              ),
            ),
            actions: [
              TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.black54),
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: _brandGreen, foregroundColor: Colors.white),
                onPressed: _loading
                    ? null
                    : () async {
                        setSt(() => _err = null);
                        final old = _oldCtl.text;
                        final n = _newCtl.text;
                        final c = _confirmCtl.text;
                        if (old.isEmpty || n.length < 6) {
                          setSt(() => _err = 'Please provide current password and a new password (min 6 chars)');
                          return;
                        }
                        if (n != c) {
                          setSt(() => _err = 'New password and confirmation do not match');
                          return;
                        }
                        setSt(() => _loading = true);
                        try {
                          final token = await AuthService.getToken();
                          if (token == null) {
                            if (!_dismissed) setSt(() => _err = 'Not authenticated');
                            await Future.delayed(const Duration(milliseconds: 300));
                            _dismissed = true;
                            Navigator.of(ctx).pop();
                            Navigator.of(context).pushReplacementNamed('/login');
                            return;
                          }
                          final uri = Uri.parse('https://southeastasiaagriculture.com/api/v1/change_password.php');
                          final resp = await http.post(uri, body: {'token': token, 'old_password': old, 'new_password': n});
                          final j = resp.body.isNotEmpty ? jsonDecode(resp.body) : null;
                          if (resp.statusCode == 200 && j is Map && j['status'] == 'success') {
                            _dismissed = true;
                            Navigator.of(ctx).pop();
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password changed')));
                          } else {
                            String msg = 'Failed to change password';
                            if (j is Map && j['message'] != null) msg = j['message'].toString();
                            if (!_dismissed) setSt(() => _err = msg);
                          }
                        } catch (e) {
                          if (!_dismissed) setSt(() => _err = 'Network error: ${e.toString()}');
                        } finally {
                          if (!_dismissed) setSt(() => _loading = false);
                        }
                      },
                child: _loading
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Change'),
              ),
            ],
          );
        });
      },
    ).then((_) {
      _oldCtl.dispose();
      _newCtl.dispose();
      _confirmCtl.dispose();
    });
  }

  void _logout() async {
    // clear persisted login state and navigate to login
    await AuthService.logout();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text('Profile'),
        actions: [
          if (!_editing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: _startEdit,
              tooltip: 'Edit',
            ),
          if (_editing) ...[
            IconButton(icon: const Icon(Icons.check), onPressed: _saveProfile, tooltip: 'Save'),
            IconButton(icon: const Icon(Icons.close), onPressed: _cancelEdit, tooltip: 'Cancel'),
          ]
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              if (_loadingUser) const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Center(child: CircularProgressIndicator()),
              ),
              if (_loadError != null) Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(_loadError!, style: const TextStyle(color: Colors.red)),
              ),
              Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.green.shade100,
                    child: const Icon(Icons.person, size: 48, color: Colors.green),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _editing
                            ? TextField(controller: _nameCtl, decoration: const InputDecoration(labelText: 'Name'))
                            : Text(_name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        _editing
                            ? TextField(controller: _phoneCtl, decoration: const InputDecoration(labelText: 'Phone'))
                            : Text(_phone, style: const TextStyle(color: Colors.black54)),
                        const SizedBox(height: 4),
                        // Email is readonly and cannot be changed
                        _editing
                            ? TextField(controller: _emailCtl, decoration: const InputDecoration(labelText: 'Email'), readOnly: true)
                            : Text(_email, style: const TextStyle(color: Colors.black54)),
                      ],
                    ),
                  )
                ],
              ),

              const SizedBox(height: 20),

              // Divider
              const Divider(),

              // Options
              ListTile(
                leading: const Icon(Icons.lock_outline),
                title: const Text('Change Password'),
                trailing: const Icon(Icons.chevron_right),
                onTap: _showChangePasswordDialog,
              ),

              ListTile(
                leading: const Icon(Icons.rule_folder_outlined),
                title: const Text('Terms & Conditions'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showPolicyFromApi('terms.php', 'Terms & Conditions'),
              ),

              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text('Privacy Policy'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showPolicyFromApi('privacy.php', 'Privacy Policy'),
              ),

              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('About App'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      title: const Text('About App', style: TextStyle(fontWeight: FontWeight.w700)),
                      content: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('Southeast Asia Agriculture', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                            SizedBox(height: 6),
                            Text('Version: 1.0.0'),
                            SizedBox(height: 8),
                            //Text('This app provides agriculture news, guides and resources for Southeast Asia.'),
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  );
                },
              ),

              const Spacer(),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _logout,
                        icon: const Icon(Icons.logout_outlined),
                        label: const Text('Logout'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        currentIndex: 3,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.black54,
        onTap: (i) async {
          if (i == 0) {
            Navigator.of(context).pushReplacementNamed('/home');
            return;
          }
          if (i == 1) {
            Navigator.of(context).pushReplacementNamed('/news');
            return;
          }
          if (i == 2) {
            final loggedIn = await AuthService.isLoggedIn();
            if (loggedIn) Navigator.of(context).pushReplacementNamed('/buyers_guide');
            else Navigator.of(context).pushNamed('/login');
            return;
          }
          if (i == 3) {
            // already on profile; do nothing
            return;
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.article), label: 'News'),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark_outline), label: 'Buyers Guide'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}
