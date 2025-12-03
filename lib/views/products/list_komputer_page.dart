import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../models/computer.dart';

class ListKomputer extends StatefulWidget {
  const ListKomputer({super.key});

  @override
  State<ListKomputer> createState() => _ListKomputerState();
}

class _ListKomputerState extends State<ListKomputer> {
  late Future<List<Computer>> _computersFuture;
  final String _apiUrl = "https://computers-shop.vercel.app/computers";

  // 🎨 PALET WARNA UTAMA (SAMA DENGAN HALAMAN LAIN)
  final Color _bgColor = const Color(0xFFFCF5EE); // background lembut halaman
  final Color _cardColor = const Color(0xFFF7F8FA); // calm light grey for cards
  final Color _primary = const Color(0xFF850E35); // warna utama (appbar, judul)
  final Color _accent = const Color(
    0xFFEE6983,
  ); // warna aksen (harga, highlight)
  final Color _mutedText = const Color(
    0xFF850E35,
  ); // warna teks sekunder (dipakai dengan opacity)

  @override
  void initState() {
    super.initState();
    _computersFuture = _fetchComputers();
  }

  Future<List<Computer>> _fetchComputers() async {
    try {
      final response = await http.get(Uri.parse(_apiUrl));

      if (response.statusCode == 200) {
        return computerFromJson(response.body);
      } else {
        throw Exception('Gagal memuat data komputer. (${response.statusCode})');
      }
    } catch (e) {
      debugPrint('Error fetching computers: $e');
      throw Exception('Gagal terhubung ke server: $e');
    }
  }

  String _formatPrice(int price) {
    return 'Rp ${price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          _bgColor, // 🎨 background utama pakai warna lembut FCF5EE
      appBar: AppBar(
        backgroundColor:
            _primary, // 🎨 appbar pakai warna utama maroon 0xFF850E35
        centerTitle: true,
        title: const Text(
          'Daftar Produk Komputer',
          style: TextStyle(
            color: Colors.white, // 🎨 teks appbar putih biar kontras
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(
          color: Colors.white, // 🎨 icon back putih juga
        ),
        elevation: 2,
      ),
      body: FutureBuilder<List<Computer>>(
        future: _computersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                'Terjadi kesalahan:\n${snapshot.error}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _primary, // 🎨 teks error pakai warna utama
                ),
              ),
            );
          } else if (snapshot.hasData) {
            final computers = snapshot.data!;
            if (computers.isEmpty) {
              return Center(
                child: Text(
                  'Tidak ada produk komputer.',
                  style: TextStyle(
                    color: _mutedText.withOpacity(0.8), // 🎨 teks info lembut
                  ),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(12.0),
              itemCount: computers.length,
              itemBuilder: (context, index) {
                final computer = computers[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12.0),
                  decoration: BoxDecoration(
                    color: _cardColor.withOpacity(
                      0.96,
                    ), // 🎨 kartu item pakai pink muda
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: _primary.withOpacity(
                          0.12,
                        ), // 🎨 shadow tipis warna maroon
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 📷 GAMBAR PRODUK DENGAN SUDUT BULAT
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                        child: Image.network(
                          computer.imageUrl,
                          height: 180,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              height: 180,
                              color:
                                  _bgColor, // 🎨 saat loading pakai bg lembut
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 180,
                              color:
                                  _bgColor, // 🎨 error gambar pakai bg lembut
                              child: Icon(
                                Icons.broken_image_outlined,
                                size: 50,
                                color: _mutedText.withOpacity(
                                  0.4,
                                ), // 🎨 icon error pakai maroon pudar
                              ),
                            );
                          },
                        ),
                      ),

                      // 📄 ISI TEKS
                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 🏷 NAMA PRODUK
                            Text(
                              computer.name,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: _primary, // 🎨 judul pakai warna utama
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),

                            // 💻 TIPE PRODUK
                            Text(
                              computer.type,
                              style: TextStyle(
                                fontSize: 14,
                                color: _mutedText.withOpacity(
                                  0.7,
                                ), // 🎨 tipe pakai maroon pudar
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // 📝 DESKRIPSI
                            Text(
                              computer.description,
                              style: TextStyle(
                                fontSize: 14,
                                color: _mutedText.withOpacity(
                                  0.9,
                                ), // 🎨 deskripsi pakai maroon agak tua
                                height: 1.4,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 12),

                            // 💰 HARGA
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _formatPrice(computer.price),
                                  style: TextStyle(
                                    color:
                                        _accent, // 🎨 harga pakai warna aksen pink 0xFFEE6983
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                  ),
                                ),
                                // Bisa ditambah icon / badge kalau mau
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          } else {
            return Center(
              child: Text(
                'Tidak ada data.',
                style: TextStyle(color: _mutedText.withOpacity(0.8)),
              ),
            );
          }
        },
      ),
    );
  }
}
