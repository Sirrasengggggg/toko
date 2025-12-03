import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controllers/cart_controller.dart';
import '../../services/session_service.dart';
import '../../services/notification_service.dart';

import '../auth/login_page.dart';
import '../products/produk_page.dart';
import '../cart/cart_page.dart';
import '../profile/profile_page.dart';

class HomePage extends StatefulWidget {
  final String username;
  const HomePage({super.key, required this.username});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final CartController _cartController = CartController();
  final SessionService _sessionService = SessionService();

  String? userPhotoPath;
  StreamSubscription? _usersBoxSub;

  int _selectedIndex = 0; // index menu bottom nav yang aktif

  static const double tokoLat = -7.766287535772006;
  static const double tokoLng = 110.42621336745788;

  // ⏰ PENGATURAN FLASH SALE
  //
  // Default: flash sale dimulai 30 detik dari sekarang, durasi 5 menit
  // (biar gampang ngetes). Nanti bisa diubah lewat TimePicker.
  static const Duration _flashSaleOffsetFromNow = Duration(seconds: 30);
  static const Duration _flashSaleDuration = Duration(minutes: 5);

  late DateTime flashSaleStart;
  late DateTime flashSaleEnd;

  late Timer _timer;
  Timer? _flashSaleTimer; // timer khusus untuk trigger notifikasi lokal

  Duration _remaining = Duration.zero;

  // Flag untuk tahu posisi waktu sekarang
  bool _beforeStart = false; // belum mulai (hitung mundur ke flashSaleStart)
  bool _duringSale = false; // sedang berlangsung (hitung ke flashSaleEnd)

  String zonaTerpilih = 'WIB';
  final Map<String, Duration> offsetZona = {
    'WIB': const Duration(hours: 0),
    'WITA': const Duration(hours: 1),
    'WIT': const Duration(hours: 2),
    'London': const Duration(hours: -7),
  };

  double? jarakUser;
  bool _isLoadingLokasi = false;

  // 🎨 PALET WARNA BARU (hangat / pink)
  //
  // #FCF5EE -> sangat terang, dipakai sebagai background utama
  // #FFC4C4 -> pink muda, dipakai sebagai warna kartu/panel
  // #EE6983 -> pink cerah, dipakai sebagai aksen (badge, tombol utama, highlight)
  // #850E35 -> maroon gelap, dipakai untuk header, teks penting, bottom nav
  final Color _bgColor = const Color(0xFFFCF5EE); // background halaman
  final Color _cardColor = const Color(0xFFF7F8FA); // calm light grey for cards
  final Color _accent = const Color(0xFFEE6983); // aksen (tombol, badge)
  final Color _primary = const Color(
    0xFF850E35,
  ); // maroon gelap (header, teks utama)
  final Color _mutedText = const Color(
    0xFF850E35,
  ); // teks sekunder (pakai maroon tapi bisa dengan opacity)

  @override
  void initState() {
    super.initState();

    // Load persisted cart items (if any)
    _cartController.load().then((_) {
      if (mounted) setState(() {});
    });

    // Default pertama kali: mulai beberapa detik dari sekarang
    final now = DateTime.now();
    flashSaleStart = now.add(_flashSaleOffsetFromNow);
    flashSaleEnd = flashSaleStart.add(_flashSaleDuration);

    // Mulai timer untuk countdown
    _updateCountdown();
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _updateCountdown(),
    );

    // Jadwalkan timer lokal untuk trigger notifikasi
    _scheduleLocalFlashSaleNotification();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tanyaIzinLokasi();
      _loadUserPhoto();
      // Subscribe to changes in users box so Home updates avatar automatically
      try {
        final email = _sessionService.getEmail();
        if (email != null && email.isNotEmpty && Hive.isBoxOpen('users')) {
          final usersBox = Hive.box('users');
          _usersBoxSub = usersBox.watch(key: email).listen((event) {
            _loadUserPhoto();
          });
        }
      } catch (_) {
        // ignore
      }
    });
  }

  Future<void> _loadUserPhoto() async {
    final email = _sessionService.getEmail();
    if (email == null || email.isEmpty) return;
    try {
      final users = Hive.box('users');
      final userMap = users.get(email) as Map?;
      final path = userMap?['photoPath']?.toString();
      if (path != null && path.isNotEmpty) {
        setState(() => userPhotoPath = path);
      }
    } catch (_) {
      // ignore
    }
  }

  // ============================================================
  // LOGIC TIMER UNTUK NOTIFIKASI
  // ============================================================
  void _scheduleLocalFlashSaleNotification() {
    // Batalkan timer sebelumnya kalau ada
    _flashSaleTimer?.cancel();

    final now = DateTime.now();
    final diff = flashSaleStart.difference(now);

    if (diff.isNegative) {
      debugPrint(
        '[HomePage] Waktu flash sale sudah lewat, tidak buat timer notif.',
      );
      return;
    }

    debugPrint('[HomePage] Flash sale akan dimulai dalam: $diff');

    _flashSaleTimer = Timer(diff, () async {
      debugPrint('[HomePage] Memicu notifikasi flash sale sekarang');
      await NotificationService().showFlashSaleNow();
    });
  }

  // ============================================================
  // LOGIC COUNTDOWN & LOKASI
  // ============================================================
  void _updateCountdown() {
    final now = DateTime.now();
    setState(() {
      if (now.isBefore(flashSaleStart)) {
        // Belum mulai → hitung mundur ke waktu mulai
        _beforeStart = true;
        _duringSale = false;
        _remaining = flashSaleStart.difference(now);
      } else if (now.isBefore(flashSaleEnd)) {
        // Sedang berjalan → hitung mundur ke akhir (batas 5 menit)
        _beforeStart = false;
        _duringSale = true;
        _remaining = flashSaleEnd.difference(now);
      } else {
        // Sudah lewat → flash sale selesai
        _beforeStart = false;
        _duringSale = false;
        _remaining = Duration.zero;
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _flashSaleTimer?.cancel();
    _usersBoxSub?.cancel();
    super.dispose();
  }

  String _formatCountdown(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return "${two(d.inHours)}:"
        "${two(d.inMinutes.remainder(60))}:"
        "${two(d.inSeconds.remainder(60))}";
  }

  String _formatWaktu(DateTime waktu, String zona) {
    final konversi = waktu.add(offsetZona[zona]!);
    return DateFormat('HH:mm').format(konversi);
  }

  String _formatTanggalJam(DateTime waktu) {
    return DateFormat('dd MMM yyyy HH:mm').format(waktu);
  }

  Future<void> _logout() async {
    await _sessionService.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Future<void> _tanyaIzinLokasi() async {
    await Future.delayed(const Duration(seconds: 1));
    final izin = await Geolocator.checkPermission();

    if (izin == LocationPermission.denied ||
        izin == LocationPermission.deniedForever) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            // 📦 background dialog pakai warna kartu (pink muda)
            backgroundColor: _cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(
              'Izin Lokasi Diperlukan',
              style: TextStyle(
                color: _primary, // judul dialog pakai maroon gelap
                fontWeight: FontWeight.w700,
              ),
            ),
            content: Text(
              'Aplikasi memerlukan akses lokasi untuk menampilkan jarak ke toko.',
              style: TextStyle(
                color: _primary.withOpacity(
                  0.8,
                ), // isi dialog pakai maroon dengan opacity
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Nanti',
                  style: TextStyle(
                    color: _primary, // teks tombol "Nanti" maroon
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  await _getUserLocation();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _accent, // tombol konfirmasi pakai pink cerah
                  foregroundColor:
                      Colors.white, // teks tombol putih biar kontras
                ),
                child: const Text('Izinkan'),
              ),
            ],
          ),
        );
      }
    } else {
      _getUserLocation();
    }
  }

  Future<void> _getUserLocation() async {
    setState(() => _isLoadingLokasi = true);

    bool aktif = await Geolocator.isLocationServiceEnabled();
    if (!aktif) {
      setState(() => _isLoadingLokasi = false);
      return;
    }

    LocationPermission izin = await Geolocator.requestPermission();
    if (izin == LocationPermission.denied ||
        izin == LocationPermission.deniedForever) {
      setState(() => _isLoadingLokasi = false);
      return;
    }

    final pos = await Geolocator.getCurrentPosition();
    final jarak = Geolocator.distanceBetween(
      pos.latitude,
      pos.longitude,
      tokoLat,
      tokoLng,
    );

    setState(() {
      jarakUser = jarak / 1000;
      _isLoadingLokasi = false;
    });
  }

  Future<void> _bukaGoogleMaps() async {
    final Uri webUri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$tokoLat,$tokoLng',
    );
    final Uri geoUri = Uri.parse('geo:$tokoLat,$tokoLng?q=$tokoLat,$tokoLng');
    final Uri comGoogleMapsUri = Uri.parse(
      'comgooglemaps://?q=$tokoLat,$tokoLng',
    );

    bool launched = false;

    // Coba buka Google Maps app via skema comgooglemaps (jika terpasang)
    try {
      launched = await launchUrl(
        comGoogleMapsUri,
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      debugPrint('Error launching comgooglemaps: $e');
      launched = false;
    }
    if (launched) return;

    // Coba skema geo (umum di Android)
    try {
      launched = await launchUrl(geoUri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Error launching geo URI: $e');
      launched = false;
    }
    if (launched) return;

    // Fallback ke web (browser)
    try {
      launched = await launchUrl(webUri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Error launching web URI: $e');
      launched = false;
    }

    if (!launched) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal membuka Google Maps. Pastikan aplikasi Maps atau browser tersedia.',
          ),
        ),
      );
    }
  }

  
  Future<void> _aturWaktuFlashSale() async {
    final now = DateTime.now();

    final initialTime = TimeOfDay(
      hour: flashSaleStart.hour,
      minute: flashSaleStart.minute,
    );

    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      helpText: 'Pilih Jam Mulai Flash Sale',
      builder: (context, child) {
        
        return Theme(
          data: Theme.of(context).copyWith(
            timePickerTheme: TimePickerThemeData(
              backgroundColor: _bgColor, 
              hourMinuteTextColor: _primary,
              dialBackgroundColor: _cardColor, 
              dialHandColor: _accent, 
              entryModeIconColor: _primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null) return;

    
    DateTime newStart = DateTime(
      now.year,
      now.month,
      now.day,
      picked.hour,
      picked.minute,
    );

   
    if (newStart.isBefore(now)) {
      newStart = newStart.add(const Duration(days: 1));
    }

    final newEnd = newStart.add(_flashSaleDuration);

    setState(() {
      flashSaleStart = newStart;
      flashSaleEnd = newEnd;
    });
    _updateCountdown();

   
    _scheduleLocalFlashSaleNotification();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Flash sale dijadwalkan: ${_formatTanggalJam(flashSaleStart)}',
        ),
        backgroundColor: _accent, 
      ),
    );
  }

 
  PreferredSizeWidget _buildAppBar() {
    String title;

    if (_selectedIndex == 0) {
      title = "Apipi Sentral"; 
    } else if (_selectedIndex == 1) {
      title = "Produk";
    } else if (_selectedIndex == 2) {
      title = "Keranjang";
    } else {
      title = "Profil";
    }

    return AppBar(
      backgroundColor: _primary, 
      elevation: 0.5,
      title: Text(
        title,
        style: TextStyle(
          color: _bgColor, 
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.logout),
          color: _bgColor, 
          onPressed: _logout,
        ),
      ],
    );
  }

 
  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildHomeContent();
      case 1:
        return ProdukPage(cartController: _cartController);
      case 2:
        return CartPage(controller: _cartController);
      case 3:
        return const ProfilePage();
      default:
        return _buildHomeContent();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor, 
      appBar: _buildAppBar(),
      body: _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: _primary, 
        currentIndex: _selectedIndex,
        selectedItemColor: _bgColor, 
        unselectedItemColor: _bgColor.withOpacity(
          0.6,
        ), 
        type: BottomNavigationBarType.fixed,
        onTap: (i) => setState(() => _selectedIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Beranda"),
          BottomNavigationBarItem(icon: Icon(Icons.inventory), label: "Produk"),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: "Keranjang",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profil"),
        ],
      ),
    );
  }


  Widget _buildHomeContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _cardColor.withOpacity(
                0.95,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: _primary.withOpacity(0.18), 
                  blurRadius: 10.0,
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: _accent.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: CircleAvatar(
                    radius: 26,
                    backgroundColor: _accent.withOpacity(0.3),
                    backgroundImage:
                        (userPhotoPath != null && userPhotoPath!.isNotEmpty)
                        ? FileImage(File(userPhotoPath!))
                        : null,
                    child: (userPhotoPath == null || userPhotoPath!.isEmpty)
                        ? Icon(Icons.store, color: _primary, size: 26)
                        : null,
                  ),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Selamat datang,",
                      style: TextStyle(
                        color: _primary.withOpacity(
                          0.8,
                        ),
                      ),
                    ),
                    Text(
                      "Di Apipi Sentral",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _primary, 
                      ),
                    ),
                    Text(
                      widget.username,
                      style: TextStyle(
                        color: _primary.withOpacity(
                          0.75,
                        ), 
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _cardColor.withOpacity(0.97), 
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: _primary.withOpacity(0.18), blurRadius: 12.0),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: _accent.withOpacity(
                          0.25,
                        ), 
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.flash_on,
                            size: 16,
                            color:
                                _primary, 
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "Flash Sale",
                            style: TextStyle(
                              color: _primary, 
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: _aturWaktuFlashSale,
                      icon: Icon(
                        Icons.schedule,
                        size: 18,
                        color: _primary, 
                      ),
                      label: Text(
                        'Atur Waktu',
                        style: TextStyle(
                          fontSize: 12,
                          color: _primary, 
                        ),
                      ),
                      style: TextButton.styleFrom(foregroundColor: _primary),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Text(
                  "Flash Sale Spesial",
                  style: TextStyle(
                    color: _primary,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Mulai (WIB): ${_formatWaktu(flashSaleStart, "WIB")} "
                  "(${_formatTanggalJam(flashSaleStart)})",
                  style: TextStyle(
                    color: _primary.withOpacity(
                      0.85,
                    ), 
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Text(
                      "Zona waktu: ",
                      style: TextStyle(
                        color: _primary.withOpacity(
                          0.85,
                        ), 
                      ),
                    ),
                    DropdownButton<String>(
                      value: zonaTerpilih,
                      dropdownColor:
                          _cardColor, 
                      style: TextStyle(
                        color: _primary,
                      ),
                      icon: Icon(
                        Icons.keyboard_arrow_down,
                        color: _primary, 
                      ),
                      items: offsetZona.keys
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => zonaTerpilih = v!),
                    ),
                  ],
                ),

                Text(
                  "Waktu di $zonaTerpilih: "
                  "${_formatWaktu(flashSaleStart, zonaTerpilih)}",
                  style: TextStyle(
                    color: _primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Text(
                      _beforeStart && _remaining.inSeconds > 0
                          ? "Mulai dalam:"
                          : _duringSale && _remaining.inSeconds > 0
                          ? "Sisa waktu flash sale:"
                          : "Flash Sale telah berakhir",
                      style: TextStyle(
                        color: (!_beforeStart && !_duringSale)
                            ? Colors
                                  .redAccent
                            : _primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (_remaining.inSeconds > 0)
                      Container(
                        margin: const EdgeInsets.only(left: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color:
                              _bgColor, 
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Text(
                          _formatCountdown(_remaining),
                          style: TextStyle(
                            color: _primary, 
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 16),

                Center(
                  child: ElevatedButton.icon(
                    onPressed: _duringSale
                        ? () => setState(() => _selectedIndex = 1)
                        : null,
                    icon: const Icon(Icons.shopping_bag_outlined),
                    label: const Text("Ikuti Sekarang"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _duringSale
                          ? _accent 
                          : _mutedText.withOpacity(
                              0.3,
                            ), 
                      foregroundColor: Colors.white, 
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          Text(
            "Lokasi Toko",
            style: TextStyle(
              color: _primary, 
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),

          Container(
            height: 230,
            decoration: BoxDecoration(
              color: _cardColor.withOpacity(0.95), 
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: _primary.withOpacity(0.15), blurRadius: 12),
              ],
            ),
            child: FlutterMap(
              options: const MapOptions(
                initialZoom: 16,
                initialCenter: LatLng(tokoLat, tokoLng),
              ),
              children: [
                TileLayer(
                  urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                ),
                const MarkerLayer(
                  markers: [
                    Marker(
                      point: LatLng(tokoLat, tokoLng),
                      width: 80,
                      height: 80,
                      child: Icon(
                        Icons.location_pin,
                        size: 40,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          if (_isLoadingLokasi)
            const Center(child: CircularProgressIndicator())
          else if (jarakUser != null)
            Text(
              "Jarak Anda: ${jarakUser!.toStringAsFixed(2)} km",
              style: TextStyle(
                color: _primary,
                fontWeight: FontWeight.w700,
              ),
            )
          else
            Text(
              "Lokasi belum diizinkan",
              style: TextStyle(
                color: _primary.withOpacity(0.8), 
              ),
            ),

          const SizedBox(height: 10),
          Center(
            child: OutlinedButton.icon(
              onPressed: _bukaGoogleMaps,
              icon: Icon(
                Icons.map,
                color: _primary,
              ),
              label: Text(
                "Buka di Google Maps",
                style: TextStyle(
                  color: _primary,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: _primary, 
                ),
                backgroundColor: _bgColor.withOpacity(
                  0.9,
                ), 
              ),
            ),
          ),

          const SizedBox(height: 24),


          Text(
            "Jam Operasional",
            style: TextStyle(
              color: _primary, 
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _cardColor.withOpacity(
                0.97,
              ), 
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: _primary.withOpacity(0.15), blurRadius: 10),
              ],
            ),
            child: Text(
              "Buka: Senin - Sabtu\nJam: 09.00 - 22.00 WIB\nTutup: Minggu",
              style: TextStyle(
                color: _primary.withOpacity(
                  0.9,
                ), 
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
