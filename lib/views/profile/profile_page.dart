import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';

import '../auth/login_page.dart';
import '../history/riwayat_page.dart';
import '../profile/pesan_kesan_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String username = '';
  String email = '';
  String? photoPath;
  final picker = ImagePicker();

  final Color _bgColor = const Color(0xFFFCF5EE);
  final Color _cardColor = const Color(0xFFF7F8FA);
  final Color _accent = const Color(0xFFEE6983);
  final Color _primary = const Color(0xFF850E35);
  final Color _mutedText = const Color(0xFF850E35);

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final session = Hive.box('session');
    final users = Hive.box('users');

    setState(() {
      email = session.get('email', defaultValue: '') as String;
      username = session.get('username', defaultValue: 'Pengguna') as String;
      final userData = users.get(email) as Map?;
      photoPath = userData?['photoPath'];
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? image = await picker.pickImage(source: source);
    if (image == null) return;

    final users = Hive.box('users');
    final userRaw = users.get(email);

    final userData = userRaw == null
        ? <String, dynamic>{}
        : Map<String, dynamic>.from(userRaw as Map);

    userData['photoPath'] = image.path;
    await users.put(email, userData);

    setState(() => photoPath = image.path);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Foto profil berhasil diperbarui!'),
        backgroundColor: _primary,
      ),
    );
  }

  void _showImageSourcePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _bgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                height: 4,
                width: 40,
                decoration: BoxDecoration(
                  color: _cardColor,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Pilih Sumber Foto',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _primary,
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: Icon(Icons.camera_alt, color: _accent),
                title: Text('Kamera', style: TextStyle(color: _primary)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library, color: _accent),
                title: Text('Galeri', style: TextStyle(color: _primary)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  void _logout() async {
    final session = Hive.box('session');
    await session.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  void _openRiwayat() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RiwayatPage()),
    );
  }

  void _openPesanKesan() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PesanKesanPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 10),
              GestureDetector(
                onTap: _showImageSourcePicker,
                child: CircleAvatar(
                  radius: 55,
                  backgroundColor: _accent,
                  backgroundImage: (photoPath != null)
                      ? FileImage(File(photoPath!))
                      : null,
                  child: (photoPath == null)
                      ? const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 40,
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                username,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                email,
                style: TextStyle(
                  fontSize: 16,
                  color: _mutedText.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 30),
              Divider(color: _cardColor, thickness: 1),
              const SizedBox(height: 20),
              _buildMenuTile(
                icon: Icons.feedback_outlined,
                iconColor: _accent,
                title: 'Pesan dan Kesan',
                onTap: _openPesanKesan,
              ),
              const SizedBox(height: 10),
              _buildMenuTile(
                icon: Icons.receipt_long,
                iconColor: _accent,
                title: 'Lihat Riwayat Pembelian',
                onTap: _openRiwayat,
              ),
              const SizedBox(height: 10),
              _buildMenuTile(
                icon: Icons.logout,
                iconColor: _primary,
                title: 'Logout',
                onTap: _logout,
                isDanger: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
    bool isDanger = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _cardColor.withOpacity(0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: isDanger ? _primary : _primary.withOpacity(0.9),
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 18,
          color: _mutedText.withOpacity(0.6),
        ),
        onTap: onTap,
      ),
    );
  }
}
