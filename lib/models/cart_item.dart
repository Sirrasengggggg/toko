import 'computer.dart';

class CartItem {
  final Computer product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get total => product.price.toDouble() * quantity;
}
