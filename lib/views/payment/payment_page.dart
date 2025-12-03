import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../history/riwayat_page.dart';

class PaymentPage extends StatefulWidget {
  final double totalIDR;
  final double totalConverted;
  final String currency;
  final String symbol;
  final VoidCallback onPaymentSuccess; 

  const PaymentPage({
    super.key,
    required this.totalIDR,
    required this.totalConverted,
    required this.currency,
    required this.symbol,
    required this.onPaymentSuccess, 
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  String? _selectedMethod;
  bool _isLoading = false;

  final Color _bgColor = const Color(
    0xFFFCF5EE,
  );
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

  String _formatPrice(double price) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(price);
  }

  Future<void> _pay() async {
    if (widget.totalIDR <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Keranjang Anda masih kosong.'),
          backgroundColor:
              Colors.redAccent, 
        ),
      );
      return;
    }

    if (_selectedMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih metode pembayaran terlebih dahulu.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2));
    setState(() => _isLoading = false);

    if (!Hive.isBoxOpen('riwayat')) {
      await Hive.openBox('riwayat');
    }
    final box = Hive.box('riwayat');

    final session = Hive.box('session');
    final email = session.get('email');

    final List userRiwayat = box.get(email, defaultValue: []).cast<Map>();

    userRiwayat.add({
      'total': widget.totalIDR,
      'method': _selectedMethod!,
      'tanggal': DateFormat('dd MMM yyyy, HH:mm').format(DateTime.now()),
      'mataUang': widget.currency,
      'totalConverted': widget.totalConverted,
      'symbol': widget.symbol,
    });

    await box.put(email, userRiwayat);

    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        backgroundColor:
            _bgColor, 
        title: Row(
          children: [
            const Icon(
              Icons.check_circle,
              color: Colors.green, 
              size: 28,
            ),
            const SizedBox(width: 8),
            Text(
              'Pembayaran Berhasil',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: _primary, 
              ),
            ),
          ],
        ),
        content: Text(
          'Pembayaran sebesar ${_formatPrice(widget.totalIDR)} '
          'berhasil menggunakan metode $_selectedMethod!',
          style: TextStyle(
            color: _mutedText.withOpacity(
              0.85,
            ), 
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const RiwayatPage()),
              );
            },
            child: Text(
              'Lihat Riwayat',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color:
                    _accent, 
              ),
            ),
          ),
        ],
      ),
    );

    widget.onPaymentSuccess();
  }

  void _processPayment() async {
    setState(() => _isLoading = true);

    await Future.delayed(
      const Duration(seconds: 2),
    ); 

    setState(() => _isLoading = false);

    widget.onPaymentSuccess(); 

    if (!mounted) return;
    Navigator.of(context).pop(); 
  }

  Widget _option(String label, IconData icon) {
    return Card(
  
      color: _cardColor.withOpacity(0.9),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Radio<String>(
          value: label,
          groupValue: _selectedMethod,
          onChanged: (v) => setState(() => _selectedMethod = v),
          activeColor:
              _primary, 
        ),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: _primary, 
          ),
        ),
        trailing: Icon(
          icon,
          color:
              _accent, 
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool canPay = widget.totalIDR > 0 && _selectedMethod != null;

    return Scaffold(
      backgroundColor:
          _bgColor, 
      appBar: AppBar(
        title: const Text(
          'Pembayaran',
          style: TextStyle(
            color: Colors.white, 
            fontWeight: FontWeight.bold,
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
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pilih Metode Pembayaran',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: _primary, 
              ),
            ),
            const SizedBox(height: 10),

            _option('Transfer Bank', Icons.account_balance),
            _option('GoPay', Icons.qr_code_2),
            _option('DANA', Icons.account_balance_wallet_outlined),

            const Spacer(),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _cardColor.withOpacity(
                  0.9,
                ), 
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _primary.withOpacity(
                    0.15,
                  ), 
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Pembayaran:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color:
                          _primary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${_formatPrice(widget.totalIDR)} (IDR)',
                    style: TextStyle(
                      fontSize: 16,
                      color: _mutedText.withOpacity(
                        0.9,
                      ), 
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (widget.currency != 'IDR')
                    Text(
                      '${widget.symbol} ${widget.totalConverted.toStringAsFixed(2)} (${widget.currency})',
                      style: TextStyle(
                        fontSize: 15,
                        color: _accent, 
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: canPay && !_isLoading ? _pay : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: canPay
                      ? _primary 
                      : _primary.withOpacity(
                          0.4,
                        ), 
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 2,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      )
                    : const Text(
                        'Bayar Sekarang',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white, 
                          fontWeight: FontWeight.bold,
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
