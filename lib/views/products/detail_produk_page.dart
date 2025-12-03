import 'package:flutter/material.dart';

import '../../controllers/cart_controller.dart';
import '../../models/computer.dart';
import 'review_section.dart'; 

class DetailProdukPage extends StatelessWidget {
  final Computer computer;
  final CartController? cartController;

  DetailProdukPage({super.key, required this.computer, this.cartController});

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

  String _formatPrice(int price) =>
      'Rp ${price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          _bgColor, 
      appBar: AppBar(
        title: Text(
          computer.name,
          style: const TextStyle(
            color: Colors.white, 
          ),
        ),
        backgroundColor:
            _primary, 
        iconTheme: const IconThemeData(
          color: Colors.white, 
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _cardColor.withOpacity(
              0.95,
            ), 
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: _primary.withOpacity(0.12), 
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
             
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    computer.imageUrl,
                    height: 220,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) =>
                        const Icon(Icons.broken_image, size: 80),
                  ),
                ),
              ),

              const SizedBox(height: 16),

            
              Text(
                computer.name,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _primary, 
                ),
              ),

              const SizedBox(height: 6),

              Text(
                computer.type,
                style: TextStyle(
                  color: _mutedText.withOpacity(
                    0.7,
                  ), 
                  fontStyle: FontStyle.italic,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                _formatPrice(computer.price),
                style: TextStyle(
                  fontSize: 18,
                  color: _accent, 
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                computer.description,
                style: TextStyle(
                  color: _mutedText.withOpacity(
                    0.85,
                  ), // 🎨 deskripsi pakai maroon dengan opacity
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 20),

              // ⭐ SECTION ULASAN / REVIEW
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color:
                      _bgColor, // 🎨 background review sedikit beda (lebih terang)
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _primary.withOpacity(
                      0.15,
                    ), // 🎨 border tipis warna utama
                  ),
                ),
                child: ReviewSection(productId: computer.id),
              ),

              const SizedBox(height: 20),

              // 🛒 TOMBOL TAMBAH KE KERANJANG
              if (cartController != null)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      cartController!.addComputer(computer);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Produk ditambahkan ke keranjang'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.add_shopping_cart),
                    label: const Text('Tambah ke Keranjang'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary, // 🎨 tombol utama pakai maroon
                      foregroundColor:
                          Colors.white, // 🎨 teks & icon tombol putih
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 2,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
