import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/product.dart';

/// طبقة الاتصال الحقيقية المباشرة مع قاعدة بيانات Supabase (REST API)
/// أي تعديل في لوحة التحكم (منتج، قسم، كود خصم، حالة طلب) يظهر هنا مباشرةً.
class MaqwatiApiService {
  String get _rest => AppConfig.apiBaseUrl;
  Map<String, String> get _headers => AppConfig.supabaseHeaders;

  Future<List<Product>> fetchProducts() async {
    if (!AppConfig.isBackendConfigured) return [];
    final uri = Uri.parse(
      '$_rest/products?is_available=eq.true&order=created_at.desc',
    );
    final res = await http
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) return [];
    final List data = jsonDecode(res.body) as List;
    return data.map((j) {
      final map = j as Map<String, dynamic>;
      return Product(
        id: map['id'].toString(),
        name: map['name']?.toString() ?? '',
        category: map['category']?.toString() ?? 'قات قطف اليوم',
        origin: map['origin']?.toString() ?? '',
        price: (map['price'] as num?)?.toDouble() ?? 0,
        badge: (map['stock'] as num?) != null && (map['stock'] as num) > 0
            ? 'متوفر الآن'
            : null,
        description: map['description']?.toString() ?? '',
        rating: 5.0,
        reviewsCount: (map['sales_count'] as num?)?.toInt() ?? 0,
        freshnessLabel: 'قطف اليوم',
        accentShade: 0,
      );
    }).toList();
  }

  Future<List<String>> fetchCategories() async {
    if (!AppConfig.isBackendConfigured) return AppConfig.defaultCategories;
    final uri = Uri.parse(
      '$_rest/categories?is_active=eq.true&order=sort_order.asc',
    );
    final res = await http
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) return AppConfig.defaultCategories;
    final List data = jsonDecode(res.body) as List;
    final names = data
        .map((e) => (e as Map<String, dynamic>)['name']?.toString() ?? '')
        .where((s) => s.isNotEmpty)
        .toList();
    return ['الكل', ...names];
  }

  Future<Map<String, dynamic>?> fetchAppSettings() async {
    if (!AppConfig.isBackendConfigured) return null;
    final uri = Uri.parse('$_rest/app_settings?id=eq.1&limit=1');
    final res = await http
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) return null;
    final List data = jsonDecode(res.body) as List;
    if (data.isEmpty) return null;
    return data.first as Map<String, dynamic>;
  }

  Future<bool> submitOrder(Map<String, dynamic> payload) async {
    if (!AppConfig.isBackendConfigured) return false;
    final orderNumber = payload['order_number']?.toString() ??
        'MQ-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final body = {
      'order_number': orderNumber,
      'customer_name': payload['customer_name'] ?? 'عميل مقوتي',
      'customer_phone': payload['customer_phone'] ?? '',
      'city': payload['city'] ?? 'عدن',
      'address_details': payload['address_details'] ?? '',
      'items_summary': payload['items_summary'] ?? '',
      'items_json': payload['items_json'] ?? [],
      'subtotal': payload['subtotal'] ?? 0,
      'discount': payload['discount'] ?? 0,
      'delivery_fee': payload['delivery_fee'] ?? 0,
      'total': payload['total'] ?? 0,
      'coupon_code': payload['coupon_code'],
      'payment_method': payload['payment_method'] ?? 'عند الاستلام',
      'status': 'قيد الانتظار',
      'driver_name': 'لم يُعيّن بعد',
    };
    final uri = Uri.parse('$_rest/orders');
    final res = await http
        .post(uri, headers: _headers, body: jsonEncode(body))
        .timeout(const Duration(seconds: 15));
    return res.statusCode >= 200 && res.statusCode < 300;
  }

  Future<Map<String, dynamic>?> validateCoupon(
    String code,
    double subtotal,
  ) async {
    if (!AppConfig.isBackendConfigured) return null;
    final cleanCode = Uri.encodeQueryComponent(code.trim().toUpperCase());
    final uri = Uri.parse(
      '$_rest/coupons?code=eq.$cleanCode&is_active=eq.true&limit=1',
    );
    final res = await http
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) return null;
    final List data = jsonDecode(res.body) as List;
    if (data.isEmpty) return null;
    final coupon = data.first as Map<String, dynamic>;
    final used = (coupon['used_count'] as num?)?.toInt() ?? 0;
    final limit = (coupon['usage_limit'] as num?)?.toInt() ?? 100;
    if (used >= limit) return null;
    final percent = (coupon['discount_percent'] as num?)?.toDouble() ?? 0;
    final discountAmount = (subtotal * percent) / 100.0;
    return {
      'valid': true,
      'code': coupon['code'],
      'discount_percent': percent.toInt(),
      'discount_amount': discountAmount,
    };
  }

  Future<List<Map<String, dynamic>>> fetchActiveDrivers() async {
    if (!AppConfig.isBackendConfigured) return [];
    final uri = Uri.parse('$_rest/drivers?status=neq.${Uri.encodeQueryComponent('غير متصل')}');
    final res = await http
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) return [];
    return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
  }
}
