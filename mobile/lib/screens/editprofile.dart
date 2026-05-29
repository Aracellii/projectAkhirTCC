import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../api_config.dart'; // Pastikan path ini benar

class EditProfilScreen extends StatefulWidget {
  const EditProfilScreen({super.key});

  @override
  State<EditProfilScreen> createState() => _EditProfilScreenState();
}

class _EditProfilScreenState extends State<EditProfilScreen> {
  final _formKey = GlobalKey<FormState>();
  final Color _primaryColor = const Color(0xFF0C4A6E);

  late TextEditingController _usernameController;
  late TextEditingController _emailController;
  late TextEditingController _newPasswordController;
  late TextEditingController _confirmPasswordController;

  bool _isLoading = false;
  String? _imagePath;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  int? _readUserIdFromJwt(String token) {
    try {
      final parts = token.split('.');
      if (parts.length < 2) return null;
      final payload = base64Url.normalize(parts[1]);
      final decoded = utf8.decode(base64Url.decode(payload));
      final data = jsonDecode(decoded);
      final dynamic userIdValue = data['user_id'];
      if (userIdValue is int) return userIdValue;
      return int.tryParse(userIdValue?.toString() ?? '');
    } catch (_) {
      return null;
    }
  }

  Future<int?> _getUserId(SharedPreferences prefs) async {
    final int? storedId = prefs.getInt('user_id');
    if (storedId != null) return storedId;

    final String? storedIdString = prefs.getString('user_id');
    final int? parsedId = int.tryParse(storedIdString ?? '');
    if (parsedId != null) {
      await prefs.setInt('user_id', parsedId);
      return parsedId;
    }

    final token = prefs.getString('token');
    if (token == null || token.isEmpty) return null;
    final int? tokenId = _readUserIdFromJwt(token);
    if (tokenId != null) {
      await prefs.setInt('user_id', tokenId);
      return tokenId;
    }

    return null;
  }

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController();
    _emailController = TextEditingController();
    _newPasswordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();

    // Ambil dari local dulu
    String? savedUsername = prefs.getString('username');
    String? savedEmail = prefs.getString('email');
    final int? userId = await _getUserId(prefs);

    // Jika email kosong, coba ambil data terbaru dari server
    if ((savedEmail == null || savedEmail.isEmpty) && userId != null) {
      try {
        final token = prefs.getString('token');
        final response = await http.get(
          Uri.parse('$apiStoreBaseUrl/users/$userId'),
          headers: {'Authorization': 'Bearer $token'},
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body)['data'];
          savedEmail = data['email'];
          // Simpan ke pref agar nanti tidak perlu fetch lagi
          await prefs.setString('email', savedEmail ?? '');
        }
      } catch (e) {
        debugPrint("Gagal memuat email dari server: $e");
      }
    }

    setState(() {
      _usernameController.text = savedUsername ?? '';
      _emailController.text = savedEmail ?? '';
    });
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
    );
    if (image != null) {
      setState(() => _imagePath = image.path);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final userId = await _getUserId(prefs);

      if (userId == null) {
        throw Exception('User ID tidak ditemukan, silakan login ulang.');
      }

      final response = await http.put(
        Uri.parse('$apiStoreBaseUrl/users/$userId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'username': _usernameController.text.trim(),
          'email': _emailController.text.trim(),
        }),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        // Ambil data dari response (data user yang sudah terupdate)
        final updatedData = responseData['data'];

        // Update Local Storage dengan data baru dari server
        await prefs.setString('username', updatedData['username']);
        await prefs.setString('email', updatedData['email']);

        final newPassword = _newPasswordController.text.trim();
        if (newPassword.isNotEmpty) {
          await _changePassword(userId, token, newPassword);
        }

        if (mounted) {
          Navigator.pop(context, true); // Kembali ke halaman sebelumnya
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profil berhasil diperbarui')),
          );
        }
      } else {
        throw Exception(
          'Gagal update: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      if (mounted) _showError('Error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Future<void> _changePassword(
    int userId,
    String? token,
    String newPassword,
  ) async {
    final response = await http.put(
      Uri.parse('$apiStoreBaseUrl/users/$userId/password'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'newPassword': newPassword}),
    );

    if (response.statusCode == 200) {
      _newPasswordController.clear();
      _confirmPasswordController.clear();
      return;
    }

    throw Exception(
      'Gagal ganti password: ${response.statusCode} - ${response.body}',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Edit Profil',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.grey[200],
                    backgroundImage: (_imagePath != null)
                        ? FileImage(File(_imagePath!))
                        : null,
                    child: (_imagePath == null)
                        ? Icon(Icons.person, size: 50, color: _primaryColor)
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: InkWell(
                      onTap: _pickImage,
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: _primaryColor,
                        child: const Icon(
                          Icons.camera_alt,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildTextField(
              label: 'Username',
              controller: _usernameController,
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 20),
            _buildTextField(
              label: 'Email',
              controller: _emailController,
              icon: Icons.email_outlined,
            ),
            const SizedBox(height: 28),
            _buildTextField(
              label: 'Password Baru',
              controller: _newPasswordController,
              icon: Icons.lock_outline,
              obscureText: _obscureNewPassword,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureNewPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: _primaryColor,
                  size: 20,
                ),
                onPressed: () =>
                    setState(() => _obscureNewPassword = !_obscureNewPassword),
              ),
              validator: (value) {
                final newPassword = value?.trim() ?? '';
                final confirm = _confirmPasswordController.text.trim();
                if (newPassword.isEmpty && confirm.isEmpty) return null;
                if (newPassword.length < 6) {
                  return 'Password minimal 6 karakter';
                }
                if (confirm.isNotEmpty && confirm != newPassword) {
                  return 'Konfirmasi password tidak sama';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildTextField(
              label: 'Konfirmasi Password Baru',
              controller: _confirmPasswordController,
              icon: Icons.lock_outline,
              obscureText: _obscureConfirmPassword,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirmPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: _primaryColor,
                  size: 20,
                ),
                onPressed: () => setState(
                  () => _obscureConfirmPassword = !_obscureConfirmPassword,
                ),
              ),
              validator: (value) {
                final confirm = value?.trim() ?? '';
                final newPassword = _newPasswordController.text.trim();
                if (newPassword.isEmpty && confirm.isEmpty) return null;
                if (confirm.isEmpty) return 'Konfirmasi password wajib diisi';
                if (confirm != newPassword) {
                  return 'Konfirmasi password tidak sama';
                }
                return null;
              },
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _isLoading ? null : _saveProfile,
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Simpan Perubahan'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          validator: validator,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: _primaryColor),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
