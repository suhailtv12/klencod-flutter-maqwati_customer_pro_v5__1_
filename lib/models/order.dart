import 'cart_item.dart';
import 'driver.dart';

enum OrderStatus { ordered, preparing, onTheWay, delivered }

extension OrderStatusExt on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.ordered:
        return 'تم الطلب';
      case OrderStatus.preparing:
        return 'تم التجهيز';
      case OrderStatus.onTheWay:
        return 'في الطريق';
      case OrderStatus.delivered:
        return 'تم التوصيل';
    }
  }

  String get headline {
    switch (this) {
      case OrderStatus.ordered:
        return 'تم استلام طلبك بنجاح';
      case OrderStatus.preparing:
        return 'جاري تجهيز وتغليف طلبك';
      case OrderStatus.onTheWay:
        return 'جاري التوصيل الآن';
      case OrderStatus.delivered:
        return 'تم تسليم الطلب بنجاح';
    }
  }

  int get stepIndex => index;
}

class CustomerOrder {
  final String id;
  final String orderNumber;
  final List<CartItem> items;
  final double subtotal;
  final double deliveryFee;
  final double discount;
  final double total;
  final OrderStatus status;
  final DateTime createdAt;
  final String address;
  final String paymentMethod;
  final int etaMinutes;
  final Driver driver;

  const CustomerOrder({
    required this.id,
    required this.orderNumber,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    this.discount = 0,
    required this.total,
    required this.status,
    required this.createdAt,
    required this.address,
    required this.paymentMethod,
    required this.etaMinutes,
    required this.driver,
  });
}
