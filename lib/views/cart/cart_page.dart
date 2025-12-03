import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../controllers/cart_controller.dart';
import '../payment/payment_page.dart';

class CartPage extends StatefulWidget {
  final CartController controller;
  const CartPage({super.key, required this.controller});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  String selectedCurrency = 'IDR';
  double totalKonversi = 0.0;

  
  final Color _bgColor = const Color(
    0xFFFCF5EE,
  ); 
  final Color _cardColor = const Color(0xFFF7F8FA); 
  final Color _accent = const Color(
    0xFFEE6983,
  ); 
  final Color _primary = const Color(
    0xFF850E35,
  ); 
  final Color _mutedText = const Color(
    0xFF850E35,
  ); 

  String _getSymbol(String code) {
    switch (code) {
      case 'MYR':
        return 'RM';
      case 'EUR':
        return '€';
      case 'SGD':
        return 'S\$';
      default:
        return 'Rp';
    }
  }

  String formatHarga(double harga) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(harga);
  }

  double get totalHargaIDR => widget.controller.totalIDR;

  void _hitungKonversi() {
    setState(() {
      totalKonversi = widget.controller.convertTotal(selectedCurrency);
    });
  }

  void _tambahProduk(int index) {
    setState(() {
      widget.controller.incrementAt(index);
      _hitungKonversi();
    });
  }

  void _kurangiProduk(int index) {
    setState(() {
      widget.controller.decrementAt(index);
      _hitungKonversi();
    });
  }

  void _goToPaymentPage() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PaymentPage(
          totalIDR: widget.controller.totalPrice(),
          totalConverted: totalKonversi,
          currency: selectedCurrency,
          symbol: _getSymbol(selectedCurrency),
          onPaymentSuccess: _onPaymentSuccess, 
        ),
      ),
    );
  }

  void _onPaymentSuccess() async {
    await widget.controller.clearCart();
    if (!mounted) return;
    setState(() {}); 
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pembayaran berhasil! Keranjang telah dikosongkan.'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _hitungKonversi();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.controller.items;

    return Scaffold(
      backgroundColor: _bgColor, 
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      'Keranjang kamu masih kosong.',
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
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final price = item.product.price.toDouble();
                      final qty = item.quantity;

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        elevation: 3,
                        color: Colors
                            .white, 
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: item.product.imageUrl.isNotEmpty
                                    ? Image.network(
                                        item.product.imageUrl,
                                        width: 60,
                                        height: 60,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (
                                              context,
                                              error,
                                              stackTrace,
                                            ) => Icon(
                                              Icons.broken_image,
                                              size: 50,
                                              color: _mutedText.withOpacity(
                                                0.4,
                                              ), 
                                            ),
                                      )
                                    : Icon(
                                        Icons.image,
                                        size: 50,
                                        color: _mutedText.withOpacity(
                                          0.4,
                                        ), 
                                      ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.product.name,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color:
                                            _primary,
                                      ),
                                    ),
                                    Text(
                                      '${formatHarga(price)} x $qty',
                                      style: TextStyle(
                                        color: _mutedText.withOpacity(
                                          0.7,
                                        ), 
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      formatHarga(price * qty),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                        color:
                                            _accent, 
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    onPressed: () => _kurangiProduk(index),
                                    icon: Icon(
                                      Icons.remove_circle,
                                      color: _accent.withOpacity(
                                        0.8,
                                      ), 
                                    ),
                                  ),
                                  Text(
                                    '$qty',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color:
                                          _primary, 
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => _tambahProduk(index),
                                    icon: Icon(
                                      Icons.add_circle,
                                      color:
                                          _accent, 
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
         
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
               
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _cardColor.withOpacity(
                      0.6,
                    ), 
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Konversi Mata Uang:',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: _primary, 
                        ),
                      ),
                      const Spacer(),
                      DropdownButton<String>(
                        value: selectedCurrency,
                        dropdownColor:
                            _bgColor, 
                        style: TextStyle(
                          color: _primary, 
                        ),
                        items: widget.controller.rates.keys.map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: (newVal) {
                          setState(() {
                            selectedCurrency = newVal!;
                            _hitungKonversi();
                          });
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
               
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _cardColor.withOpacity(
                      0.9,
                    ), 
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _primary.withOpacity(
                        0.2,
                      ), 
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: _primary, 
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${formatHarga(totalHargaIDR)} (IDR)',
                        style: TextStyle(
                          fontSize: 16,
                          color: _mutedText.withOpacity(
                            0.9,
                          ), 
                        ),
                      ),
                      if (selectedCurrency != 'IDR')
                        Text(
                          '${_getSymbol(selectedCurrency)} ${totalKonversi.toStringAsFixed(2)} ($selectedCurrency)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color:
                                _accent, 
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: widget.controller.items.isEmpty
                        ? null
                        : _goToPaymentPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.controller.items.isEmpty
                          ? _mutedText.withOpacity(
                              0.3,
                            ) 
                          : _primary, 
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Lanjut ke Pembayaran',
                      style: TextStyle(
                        fontSize: 16,
                        color:
                            Colors.white, 
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
