import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../models/review.dart';
import '../../services/review_service.dart';

class ReviewSection extends StatefulWidget {
  final String productId;

  const ReviewSection({super.key, required this.productId});

  @override
  State<ReviewSection> createState() => _ReviewSectionState();
}

class _ReviewSectionState extends State<ReviewSection> {
  final ReviewService _reviewService = ReviewService();
  final TextEditingController _commentController = TextEditingController();

  List<Review> _reviews = [];
  Review? _myReview;
  int _rating = 5;
  String _email = '';
  String _username = '';
  bool _isEditing = false;

  // 🎨 PALET WARNA (SAMA DENGAN HALAMAN LAIN)
  final Color _bgColor = const Color(
    0xFFFCF5EE,
  ); // latar belakang lembut (kalau mau dipakai sebagai background section)
  final Color _cardColor = const Color(0xFFF7F8FA); // calm light grey for cards
  final Color _primary = const Color(
    0xFF850E35,
  ); // warna utama judul, teks penting
  final Color _accent = const Color(
    0xFFEE6983,
  ); // warna aksen untuk tombol / highlight (TERMASUK WARNA BINTANG)
  final Color _mutedText = const Color(
    0xFF850E35,
  ); // warna teks sekunder (nanti dipakai dengan opacity)

  @override
  void initState() {
    super.initState();
    _loadUser();
    _loadReviews();
  }

  void _loadUser() {
    final session = Hive.box('session');
    _email = session.get('email', defaultValue: '') as String;
    _username = session.get('username', defaultValue: 'Anon') as String;
  }

  void _loadReviews() {
    final all = _reviewService.getReviews(widget.productId);

    Review? my;
    if (_email.isNotEmpty) {
      final mine = all.where((r) => r.userEmail == _email).toList();
      if (mine.isNotEmpty) my = mine.first;
    }

    setState(() {
      _reviews = all;
      _myReview = my;
      if (_isEditing && _myReview != null) {
        _commentController.text = _myReview!.comment;
        _rating = _myReview!.rating;
      }
    });
  }

  Future<void> _saveReview() async {
    if (_email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan login terlebih dahulu.')),
      );
      return;
    }

    if (_commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi ulasan terlebih dahulu.')),
      );
      return;
    }

    final review = Review(
      productId: widget.productId,
      userEmail: _email,
      username: _username,
      comment: _commentController.text.trim(),
      rating: _rating,
      createdAt: DateTime.now(),
    );

    await _reviewService.upsertReview(review);

    setState(() {
      _isEditing = false;
      _commentController.clear();
      _rating = 5;
    });

    _loadReviews();

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Ulasan tersimpan!')));
  }

  Future<void> _deleteMyReview() async {
    if (_myReview == null) return;

    await _reviewService.deleteReview(widget.productId, _email);

    setState(() {
      _myReview = null;
      _commentController.clear();
      _rating = 5;
      _isEditing = false;
    });

    _loadReviews();

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Ulasan dihapus.')));
  }

  double _averageRating() {
    if (_reviews.isEmpty) return 0;
    final total = _reviews.fold<int>(0, (sum, r) => sum + r.rating);
    return total / _reviews.length;
  }

  Widget _buildStarPicker() {
    return Row(
      children: List.generate(5, (index) {
        final starIndex = index + 1;
        return IconButton(
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 32),
          icon: Icon(
            starIndex <= _rating ? Icons.star : Icons.star_border,
            color: _accent, // ⭐ BINTANG PAKAI WARNA AKSEN PINK, BUKAN KUNING
          ),
          onPressed: () {
            setState(() => _rating = starIndex);
          },
        );
      }),
    );
  }

  Widget _buildStarDisplay(int rating, {double size = 16}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        5,
        (i) => Icon(
          i < rating ? Icons.star : Icons.star_border,
          size: size,
          color:
              _accent, // ⭐ TAMPILAN BINTANG RATING JUGA PAKAI AKSEN PINK (KONSISTEN)
        ),
      ),
    );
  }

  Widget _buildMyReviewCard() {
    if (_myReview == null || _isEditing) return const SizedBox.shrink();

    final r = _myReview!;
    return Card(
      elevation: 2, // 💡 sedikit shadow biar naik
      color: _cardColor.withOpacity(
        0.95,
      ), // 🎨 kartu ulasan saya pakai warna pink cardColor
      shadowColor: _primary.withOpacity(0.15), // 🎨 shadow maroon halus
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ulasan Anda',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: _primary, // 🎨 judul pakai warna utama maroon
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  r.username,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: _primary, // 🎨 nama user pakai warna utama juga
                  ),
                ),
                const SizedBox(width: 8),
                _buildStarDisplay(r.rating),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              r.comment,
              style: TextStyle(
                color: _mutedText.withOpacity(
                  0.9,
                ), // 🎨 isi ulasan pakai maroon yang sedikit dipudarkan
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _isEditing = true;
                      _commentController.text = r.comment;
                      _rating = r.rating;
                    });
                  },
                  icon: Icon(
                    Icons.edit,
                    size: 18,
                    color:
                        _primary, // 🎨 icon edit pakai warna utama agar konsisten
                  ),
                  label: Text('Edit', style: TextStyle(color: _primary)),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: _deleteMyReview,
                  icon: const Icon(
                    Icons.delete,
                    size: 18,
                    color: Colors.red, // ❌ hapus tetap merah biar jelas
                  ),
                  label: const Text(
                    'Hapus',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormCard() {
    // kalau user sudah punya ulasan dan tidak sedang edit -> tidak perlu form
    if (_myReview != null && !_isEditing) return const SizedBox.shrink();

    return Card(
      elevation: 2,
      color: _cardColor.withOpacity(
        0.95,
      ), // 🎨 form ulasan juga pakai warna kartu pink
      shadowColor: _primary.withOpacity(0.15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _myReview == null ? 'Tulis Ulasan Anda' : 'Edit Ulasan Anda',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: _primary, // 🎨 judul form pakai warna utama
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Rating:',
              style: TextStyle(
                color: _mutedText.withOpacity(
                  0.9,
                ), // 🎨 label kecil pakai maroon pudar
              ),
            ),
            _buildStarPicker(),
            const SizedBox(height: 8),
            TextField(
              controller: _commentController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Tulis pengalamanmu dengan produk ini...',
                hintStyle: TextStyle(
                  color: _mutedText.withOpacity(
                    0.6,
                  ), // 🎨 hint text abu-maroon lembut
                ),
                filled: true,
                fillColor: _bgColor, // 🎨 isi textfield pakai background soft
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: _primary.withOpacity(
                      0.4,
                    ), // 🎨 border normal maroon pudar
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: _primary.withOpacity(0.3)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: _primary,
                    width: 1.5,
                  ), // 🎨 border fokus maroon tebal
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ElevatedButton(
                  onPressed: _saveReview,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _primary, // 🎨 tombol utama form pakai maroon
                    foregroundColor: Colors.white, // teks putih
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    _myReview == null ? 'Kirim Ulasan' : 'Simpan Perubahan',
                  ),
                ),
                if (_isEditing) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _isEditing = false;
                        _commentController.clear();
                        _rating = 5;
                      });
                    },
                    child: Text(
                      'Batal',
                      style: TextStyle(
                        color: _mutedText.withOpacity(
                          0.8,
                        ), // 🎨 tombol batal maroon pudar
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final avg = _averageRating();
    final otherReviews = _reviews
        .where((r) => _myReview == null || r.userEmail != _myReview!.userEmail)
        .toList()
        .reversed
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Ulasan Pembeli',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: _primary, // 🎨 judul section pakai warna utama maroon
              ),
            ),
            if (_reviews.isNotEmpty)
              Row(
                children: [
                  Icon(
                    Icons.star,
                    color:
                        _accent, // ⭐ BINTANG DI HEADER JUGA PINK, BUKAN KUNING
                    size: 20,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${avg.toStringAsFixed(1)} / 5',
                    style: TextStyle(
                      color: _mutedText.withOpacity(
                        0.9,
                      ), // 🎨 nilai rata-rata rating pakai maroon pudar
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '(${_reviews.length})',
                    style: TextStyle(
                      color: _mutedText.withOpacity(
                        0.7,
                      ), // 🎨 jumlah ulasan juga maroon pudar
                    ),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 12),

        // Form (kalau belum pernah review atau sedang edit)
        _buildFormCard(),
        const SizedBox(height: 12),

        // Card ulasan saya (kalau ada dan tidak sedang edit)
        _buildMyReviewCard(),
        const SizedBox(height: 12),

        // List ulasan lain
        if (_reviews.isEmpty)
          Text(
            'Belum ada ulasan. Jadilah yang pertama!',
            style: TextStyle(
              color: _mutedText.withOpacity(
                0.7,
              ), // 🎨 info kosong pakai maroon pudar
            ),
          )
        else if (otherReviews.isEmpty)
          Text(
            'Hanya ada ulasan Anda untuk saat ini.',
            style: TextStyle(color: _mutedText.withOpacity(0.7)),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: otherReviews.length,
            itemBuilder: (context, index) {
              final r = otherReviews[index];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: _accent.withOpacity(
                    0.2,
                  ), // 🎨 background avatar pakai aksen pink muda
                  child: Text(
                    r.username.isNotEmpty ? r.username[0].toUpperCase() : '?',
                    style: TextStyle(
                      color: _primary, // 🎨 huruf avatar pakai maroon
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Row(
                  children: [
                    Text(
                      r.username,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: _primary, // 🎨 nama reviewer pakai warna utama
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildStarDisplay(r.rating),
                  ],
                ),
                subtitle: Text(
                  r.comment,
                  style: TextStyle(
                    color: _mutedText.withOpacity(
                      0.9,
                    ), // 🎨 komentar pakai maroon agak pudar
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
