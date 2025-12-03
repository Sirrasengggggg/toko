import 'package:flutter/material.dart';

import '../../services/notification_service.dart';

class ControllerPage extends StatefulWidget {
  const ControllerPage({super.key});

  @override
  State<ControllerPage> createState() => _ControllerPageState();
}

class _ControllerPageState extends State<ControllerPage> {
  bool _notifikasiAktif = false;

  final Color _bgColor = const Color(0xFFFCF5EE); 
  final Color _cardColor = const Color(0xFFF7F8FA);
  final Color _primary = const Color(
    0xFF850E35,
  ); 
  final Color _accent = const Color(
    0xFFEE6983,
  ); 
  final Color _mutedText = const Color(
    0xFF850E35,
  ); 

  Future<void> _toggleNotifikasi(bool aktif) async {
    setState(() => _notifikasiAktif = aktif);

    if (aktif) {
      await NotificationService().showFlashSaleNow();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Notifikasi flash sale diaktifkan.\nContoh notifikasi baru saja ditampilkan.',
          ),
          backgroundColor:
              _primary, 
        ),
      );
    } else {
      await NotificationService().cancelFlashSale();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Notifikasi flash sale dimatikan.'),
          backgroundColor: Colors
              .redAccent,
        ),
      );
    }
  }

  Future<void> _testNotifikasiLangsung() async {
    await NotificationService().showTest();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor, 
      appBar: AppBar(
        title: const Text(
          'Pengaturan Notifikasi',
          style: TextStyle(
            color: Colors.white, 
          ),
        ),
        backgroundColor:
            _primary, 
        centerTitle: true,
        iconTheme: const IconThemeData(
          color: Colors.white, 
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 40),

            
            Icon(
              Icons.notifications_active,
              size: 90,
              color:
                  _accent, 
            ),

            const SizedBox(height: 20),

            // ✏️ JUDUL
            Text(
              'Kontrol Notifikasi Flash Sale',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _primary, 
              ),
            ),

            const SizedBox(height: 10),

           
            Text(
              'Aktifkan untuk menerima notifikasi promo menarik\n'
              'setiap kali ada Flash Sale Apipi Sentral.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _mutedText.withOpacity(
                  0.7,
                ), 
                fontSize: 15,
              ),
            ),

            const SizedBox(height: 40),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: _cardColor.withOpacity(
                  0.8,
                ), 
                borderRadius: BorderRadius.circular(16),
              ),
              child: SwitchListTile(
                title: Text(
                  'Aktifkan Notifikasi Flash Sale',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _primary, 
                  ),
                ),
                value: _notifikasiAktif,
                onChanged: _toggleNotifikasi,
                activeColor:
                    Colors.white, 
                activeTrackColor:
                    _accent, 
              ),
            ),

            const SizedBox(height: 20),

            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _testNotifikasiLangsung,
                icon: const Icon(Icons.play_arrow),
                label: const Text('Test Notifikasi Langsung'),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _accent, 
                  foregroundColor:
                      Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Kembali ke Profil'),
                style: OutlinedButton.styleFrom(
                  foregroundColor:
                      _primary, 
                  side: BorderSide(
                    color: _primary, 
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
