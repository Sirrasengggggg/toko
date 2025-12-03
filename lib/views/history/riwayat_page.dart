import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  Box? riwayatBox;

  // 🎨 PALET WARNA RIWAYAT (sama dengan halaman lain)
  final Color _bgColor = const Color(
    0xFFFCF5EE,
  ); // background utama halaman riwayat
  final Color _cardColor = const Color(0xFFF7F8FA); // calm light grey for cards
  final Color _accent = const Color(
    0xFFEE6983,
  ); // aksen (ikon, highlight total mata uang lain)
  final Color _primary = const Color(
    0xFF850E35,
  ); // warna utama (appbar, judul, teks penting)
  final Color _mutedText = const Color(
    0xFF850E35,
  ); // teks sekunder (dipakai dengan opacity)

  @override
  void initState() {
    super.initState();
    _loadBox();
  }

  Future<void> _loadBox() async {
    if (!Hive.isBoxOpen('riwayat')) {
      await Hive.openBox('riwayat');
    }
    setState(() {
      riwayatBox = Hive.box('riwayat');
    });
  }

  Future<void> _clearUserHistory(String email) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor:
            _bgColor, 
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Hapus Semua Riwayat?',
          style: TextStyle(
            color: _primary, 
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Apakah kamu yakin ingin menghapus semua riwayat pembelian kamu?',
          style: TextStyle(
            color: _mutedText.withOpacity(
              0.8,
            ), 
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Batal',
              style: TextStyle(
                color: _mutedText, 
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Hapus',
              style: TextStyle(
                color:
                    _accent, 
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await riwayatBox!.put(email, []);
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Semua riwayat kamu sudah dihapus.'),
          backgroundColor: _primary, 
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (riwayatBox == null) {
      return Scaffold(
        backgroundColor: _bgColor, 
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final session = Hive.box('session');
    final email = session.get('email');

    final data = riwayatBox!.get(email, defaultValue: []);
    List<Map<String, dynamic>> userHistory = [];

    if (data is List) {
      userHistory = data.map((e) => Map<String, dynamic>.from(e)).toList();
    }

    return Scaffold(
      backgroundColor: _bgColor, 
      appBar: AppBar(
        title: const Text(
          'Riwayat Pembelian',
          style: TextStyle(
            color: Colors.white, 
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor:
            _primary, 
        iconTheme: const IconThemeData(
          color: Colors.white, 
        ),
        actions: [
          if (userHistory.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_forever),
              tooltip: 'Hapus Semua Riwayat',
              onPressed: () => _clearUserHistory(email),
            ),
        ],
      ),
      body: userHistory.isEmpty
          ? Center(
              child: Text(
                'Belum ada riwayat pembelian.',
                style: TextStyle(
                  fontSize: 16,
                  color: _mutedText.withOpacity(
                    0.7,
                  ), 
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: userHistory.length,
              itemBuilder: (context, index) {
                final item = userHistory.reversed.toList()[index];
                final total = item['total'] ?? 0;
                final metode = item['method'] ?? '-';
                final tanggal = item['tanggal'] ?? '-';
                final currency = item['mataUang'] ?? 'IDR';
                final symbol = item['symbol'] ?? 'Rp';
                final converted = item['totalConverted'] ?? 0.0;

                return Card(
                  elevation: 3,
                  color: _cardColor.withOpacity(
                    0.9,
                  ), 
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: Icon(
                      Icons.receipt_long,
                      color: _accent, 
                    ),
                    title: Text(
                      'Total: Rp ${NumberFormat('#,###').format(total)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: _primary, 
                      ),
                    ),
                    subtitle: Text(
                      'Metode: $metode\nTanggal: $tanggal'
                      '${currency != 'IDR' ? '\n$symbol ${converted.toStringAsFixed(2)} ($currency)' : ''}',
                      style: TextStyle(
                        color: _mutedText.withOpacity(
                          0.9,
                        ), 
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
