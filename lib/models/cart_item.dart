import 'product.dart';

class CartItem {
  final Product product;
  int quantity;
  final String selectedBundle;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.selectedBundle = 'علاقة عادية',
  });

  double get unitPrice =>
      selectedBundle.contains('كبيرة') ? product.price + 1500 : product.price;

  double get totalPrice => unitPrice * quantity;
}
