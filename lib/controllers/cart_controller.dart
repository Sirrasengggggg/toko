import 'package:hive_flutter/hive_flutter.dart';

import '../models/cart_item.dart';
import '../models/computer.dart';

class CartController {
  final List<CartItem> items = [];

  final Map<String, double> rates = {
    'IDR': 1.0,
    'MYR': 3500.0,
    'EUR': 17100.0,
    'SGD': 11700.0,
  };

  static const String _boxName = 'cart';
  static const String _keyItems = 'items';

  /// Load saved cart from Hive. Call this once at app start or when controller created.
  Future<void> load() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox(_boxName);
    }
    final box = Hive.box(_boxName);
    final raw = box.get(_keyItems);
    if (raw is List) {
      items.clear();
      for (final e in raw) {
        if (e is Map) {
          try {
            final prodMap = Map<String, dynamic>.from(e['product'] ?? {});
            final product = Computer(
              id: prodMap['id']?.toString() ?? '',
              name: prodMap['name']?.toString() ?? 'Nama Tidak Tersedia',
              price: (prodMap['price'] is int)
                  ? prodMap['price'] as int
                  : int.tryParse(prodMap['price']?.toString() ?? '0') ?? 0,
              imageUrl: prodMap['imageUrl']?.toString() ?? '',
              type: prodMap['type']?.toString() ?? '',
              description: prodMap['description']?.toString() ?? '',
            );
            final qty = (e['quantity'] is int)
                ? e['quantity'] as int
                : int.tryParse(e['quantity']?.toString() ?? '1') ?? 1;
            items.add(CartItem(product: product, quantity: qty));
          } catch (_) {
            // ignore malformed entry
          }
        }
      }
    }
  }

  Future<void> _save() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox(_boxName);
    }
    final box = Hive.box(_boxName);
    final raw = items
        .map(
          (it) => {
            'product': {
              'id': it.product.id,
              'name': it.product.name,
              'price': it.product.price,
              'imageUrl': it.product.imageUrl,
              'type': it.product.type,
              'description': it.product.description,
            },
            'quantity': it.quantity,
          },
        )
        .toList();
    await box.put(_keyItems, raw);
  }

  void addComputer(Computer product) {
    final idx = items.indexWhere((e) => e.product.name == product.name);
    if (idx != -1) {
      items[idx].quantity += 1;
    } else {
      items.add(CartItem(product: product, quantity: 1));
    }
    _save();
  }

  void incrementAt(int index) {
    items[index].quantity += 1;
    _save();
  }

  void decrementAt(int index) {
    if (items[index].quantity > 1) {
      items[index].quantity -= 1;
    } else {
      items.removeAt(index);
    }
    _save();
  }

  /// Clear all items from the cart and persist the change.
  Future<void> clearCart() async {
    items.clear();
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox(_boxName);
    }
    final box = Hive.box(_boxName);
    await box.put(_keyItems, []);
  }

  double get totalIDR {
    return items.fold(0.0, (sum, e) => sum + e.total);
  }

  double convertTotal(String currency) {
    final rate = rates[currency] ?? 1.0;
    return totalIDR / rate;
  }

  /// Calculate the total price of items in the cart.
  double totalPrice() {
    return items.fold(
      0,
      (sum, item) => sum + item.product.price * item.quantity,
    );
  }
}
