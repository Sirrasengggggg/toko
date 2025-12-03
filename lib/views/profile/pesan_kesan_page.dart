import 'package:flutter/material.dart';

class PesanKesanPage extends StatelessWidget {
  const PesanKesanPage({super.key});

  // 🎨 PALET WARNA (SAMA SEPERTI HALAMAN LAIN)
  final Color _bgColor = const Color(
    0xFFFCF5EE,
  ); // 👉 warna background halaman (cream/pink lembut)
  final Color _cardColor = const Color(0xFFF7F8FA); // calm light grey for cards
  final Color _primary = const Color(
    0xFF850E35,
  ); // 👉 warna utama/maroon (AppBar, judul)
  final Color _accent = const Color(
    0xFFEE6983,
  ); // 👉 warna aksen (icon/title kecil)
  final Color _mutedText = const Color(
    0xFF850E35,
  ); // 👉 warna teks, dipakai dengan opacity agar lembut

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          _bgColor, // 🎨 background lembut biar konsisten dengan halaman lain
      appBar: AppBar(
        title: const Text(
          'Kesan dan Saran',
          style: TextStyle(
            color: Colors.white, // 🎨 teks AppBar putih biar kontras
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: _primary, // 🎨 AppBar pakai warna utama maroon
        centerTitle: true,
        iconTheme: const IconThemeData(
          color: Colors.white, // 🎨 icon back putih di AppBar
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            // ⚠️ JANGAN pakai "children: const []" lagi karena kita pakai warna dari variabel (non-const)
            children: [
              const SizedBox(height: 20),

              // 🎓 ICON ILUSTRASI MATA KULIAH
              Center(
                child: Icon(
                  Icons.school,
                  size: 80,
                  color: _accent, // 🎨 icon pakai warna aksen pink
                ),
              ),

              const SizedBox(height: 20),

              // 🧾 JUDUL BESAR
              Center(
                child: Text(
                  'Kesan & Saran terhadap Mata Kuliah\nPemrograman Aplikasi Mobile',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _primary, // 🎨 judul pakai warna utama maroon
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // 🟥 SUB JUDUL "Kesan"
              Text(
                'Kesan:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _primary, // 🎨 subjudul pakai warna utama
                ),
              ),
              const SizedBox(height: 8),

              // 📄 ISI KESAN – dibungkus card biar rapi
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _cardColor.withOpacity(
                    0.95,
                  ), // 🎨 card pakai pink pastel
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: _primary.withOpacity(
                        0.12,
                      ), // 🎨 shadow maroon lembut
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  'Secara keseluruhan, mata kuliah ini benar-benar mantap! Rasanya menantang banget, tapi juga seru. '
                  'Terima kasih banyak buat teman-teman seperjuangan yang rela begadang bareng ngerjain tugas sampai pagi entah itu pas diskusi di Discord atau nongkrong di mato.\n\n'
                  'Jujur, ngerjain tugasnya beneran nguras tenaga. Kadang sampai tidur nggak nyenyak, mandi nggak basah karena pikiran masih muter di notifikasi yang nggak muncul-muncul, haha. '
                  'Tapi di balik semua capek itu, rasanya puas banget.\n\n'
                  'Momen paling bikin senang tuh waktu fitur yang kita bikin akhirnya bisa jalan. Perasaannya tuh kayak lihat Arsenal angkat piala UCL meskipun cuma di mimpi, tapi bahagianya sama!',
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    color: _mutedText.withOpacity(
                      0.9,
                    ), // 🎨 teks isi pakai maroon lembut
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 🟥 SUB JUDUL "Saran"
              Text(
                'Saran:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _primary, // 🎨 subjudul pakai warna utama
                ),
              ),
              const SizedBox(height: 8),

              // 📄 ISI SARAN – juga dibungkus card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _cardColor.withOpacity(
                    0.95,
                  ), // 🎨 card pakai pink pastel
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: _primary.withOpacity(0.12),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  'Semoga ke depannya bisa lebih baik lagi! Jangan suka nunda-nunda tugas, sekecil apa pun itu, karena kalau sudah numpuk rasanya kayak debug error yang nggak kelar-kelar.\n\n'
                  'Terus, semoga bisa lebih rajin explore tentang Flutter dan dependency kesayangan biar makin jago bikin aplikasi yang keren dan efisien. '
                  'Pokoknya, tetap semangat belajar dan jangan takut coba hal baru!',
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    color: _mutedText.withOpacity(
                      0.9,
                    ), // 🎨 isi saran sama nuansa dengan kesan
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
