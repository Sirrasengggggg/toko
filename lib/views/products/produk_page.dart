import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../controllers/cart_controller.dart';
import '../../models/computer.dart';
import '../../models/review.dart';
import '../../services/review_service.dart';
import 'detail_produk_page.dart';

class ProdukPage extends StatefulWidget {
  final CartController cartController;

  const ProdukPage({super.key, required this.cartController});

  @override
  State<ProdukPage> createState() => _ProdukPageState();
}

class _ProdukPageState extends State<ProdukPage> {
  late Future<List<Computer>> _computersFuture;
  List<Computer> _allComputers = [];
  List<Computer> _filteredComputers = [];
  final TextEditingController _searchController = TextEditingController();

  final String _apiUrl = "https://computers-shop.vercel.app/computers";

  final ReviewService _reviewService = ReviewService(); // ⬅️ service ulasan

  // 🎨 PALET WARNA SAMA DENGAN HOMEPAGE
  final Color _bgColor = const Color(
    0xFFFCF5EE,
  ); // background halaman (beige/pink sangat lembut)
  final Color _cardColor = const Color(0xFFF7F8FA); // calm light grey for cards
  final Color _accent = const Color(
    0xFFEE6983,
  ); // aksen: harga, ikon utama, highlight (pink cerah)
  final Color _primary = const Color(
    0xFF850E35,
  ); // warna utama: app bar, judul, teks penting (maroon)
  final Color _mutedText = const Color(
    0xFF850E35,
  ); // teks sekunder (dipakai dengan opacity supaya lembut)

  @override
  void initState() {
    super.initState();
    _computersFuture = _fetchComputers();
  }

  Future<List<Computer>> _fetchComputers() async {
    final response = await http.get(Uri.parse(_apiUrl));
    if (response.statusCode == 200) {
      final list = computerFromJson(response.body);
      _allComputers = list;
      _filteredComputers = list;
      return list;
    } else {
      throw Exception('Gagal memuat data');
    }
  }

  void _filterComputers(String query) {
    final q = query.toLowerCase();
    setState(() {
      _filteredComputers = _allComputers
          .where(
            (c) =>
                c.name.toLowerCase().contains(q) ||
                c.type.toLowerCase().contains(q),
          )
          .toList();
    });
  }

  String _formatPrice(int price) {
    return 'Rp ${price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }

  /// 🔹 Hitung rata-rata rating & jumlah ulasan untuk 1 produk
  (double avg, int count) _getRatingInfo(String productId) {
    final List<Review> reviews = _reviewService.getReviews(productId);
    if (reviews.isEmpty) return (0.0, 0);
    final total = reviews.fold<int>(0, (sum, r) => sum + r.rating);
    final avg = total / reviews.length;
    return (avg, reviews.length);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor, // 🎨 background utama halaman produk

      body: FutureBuilder<List<Computer>>(
        future: _computersFuture,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(
                color: _primary, // 🎨 loading spinner pakai maroon
              ),
            );
          }
          if (snap.hasError) {
            return Center(
              child: Text(
                'Error: ${snap.error}',
                style: TextStyle(
                  color: _primary, // 🎨 teks error maroon biar konsisten
                ),
              ),
            );
          }
          final list = snap.data ?? [];
          if (list.isEmpty) {
            return Center(
              child: Text(
                'Tidak ada produk.',
                style: TextStyle(
                  color: _mutedText.withOpacity(
                    0.8,
                  ), // 🎨 teks info pakai maroon dengan opacity
                ),
              ),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: TextField(
                  controller: _searchController,
                  onChanged: _filterComputers,
                  decoration: InputDecoration(
                    hintText: 'Cari komputer...',
                    hintStyle: TextStyle(
                      color: _mutedText.withOpacity(
                        0.6,
                      ), // 🎨 hint search pink-maroon lembut
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: _primary, // 🎨 ikon search maroon
                    ),
                    filled: true,
                    fillColor: _bgColor, // 🎨 background field = beige
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide(
                        color: _primary.withOpacity(
                          0.2,
                        ), // 🎨 border tipis maroon transparan
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide(
                        color: _primary.withOpacity(
                          0.2,
                        ), // 🎨 border saat normal
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide(
                        color: _accent, // 🎨 border saat fokus pink cerah
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: _filteredComputers.isEmpty
                    ? Center(
                        child: Text(
                          'Produk tidak ditemukan.',
                          style: TextStyle(
                            color: _mutedText.withOpacity(
                              0.8,
                            ), // 🎨 teks info maroon lembut
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(8.0),
                        itemCount: _filteredComputers.length,
                        itemBuilder: (context, index) {
                          final comp = _filteredComputers[index];

                          // 🔹 Ambil info rating produk ini
                          final (avg, count) = _getRatingInfo(comp.id);

                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailProdukPage(
                                    computer: comp,
                                    cartController: widget.cartController,
                                  ),
                                ),
                              );
                            },
                            child: Card(
                              margin: const EdgeInsets.only(bottom: 12.0),
                              clipBehavior: Clip.antiAlias,
                              elevation: 4,
                              surfaceTintColor: Colors
                                  .transparent, // hilangkan overlay material3
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              color: _cardColor.withOpacity(
                                0.96,
                              ), // 🎨 background kartu produk = pink muda
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Image.network(
                                    comp.imageUrl,
                                    height: 160,
                                    fit: BoxFit.cover,
                                    errorBuilder: (c, e, s) => Icon(
                                      Icons.broken_image,
                                      color: _mutedText.withOpacity(0.6),
                                    ), // 🎨 icon error pakai maroon lembut
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          comp.name,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                            color:
                                                _primary, // 🎨 nama produk maroon
                                          ),
                                        ),
                                        Text(
                                          comp.type,
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: _mutedText.withOpacity(
                                              0.7,
                                            ), // 🎨 tipe produk maroon agak pudar
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          comp.description,
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: _primary.withOpacity(
                                              0.9,
                                            ), // 🎨 deskripsi pakai maroon agak soft
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  _formatPrice(comp.price),
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color:
                                                        _accent, // 🎨 harga pakai pink cerah (#EE6983)
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Row(
                                                  children: [
                                                    Icon(
                                                      Icons.star,
                                                      size: 16,
                                                      color:
                                                          _accent, // 🎨 ikon bintang juga pink cerah
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      count == 0
                                                          ? 'Belum ada ulasan'
                                                          : '${avg.toStringAsFixed(1)} (${count} ulasan)',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color: _mutedText
                                                            .withOpacity(
                                                              0.8,
                                                            ), // 🎨 teks rating maroon lembut
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            IconButton(
                                              icon: const Icon(
                                                Icons.add_shopping_cart,
                                              ),
                                              color:
                                                  _accent, // 🎨 icon keranjang pakai pink cerah
                                              onPressed: () {
                                                widget.cartController
                                                    .addComputer(comp);
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: const Text(
                                                      'Produk ditambahkan ke keranjang',
                                                    ),
                                                    backgroundColor:
                                                        _primary, // 🎨 snackbar tambah ke keranjang maroon
                                                    duration: const Duration(
                                                      seconds: 1,
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
