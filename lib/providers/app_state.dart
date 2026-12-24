import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../models/cart_item.dart';
import '../models/driver.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/user_profile.dart';
import '../services/api_service.dart';

/// حالة التطبيق الحقيقية بدون أي منتجات أو طلبات وهمية مسبقة.
/// يتم جلب الأصناف والطلبات والعروض مباشرةً من الخادم / لوحة التحكم عند الربط.
class AppState extends ChangeNotifier {
  final MaqwatiApiService _api = MaqwatiApiService();

  List<Product> _products = [];
  List<String> _categories = List.of(AppConfig.defaultCategories);
  final List<CartItem> _cart = [];
  final Set<String> _favoriteIds = {};
  final List<CustomerOrder> _orders = [];
  final List<WalletTransaction> _transactions = [];
  final List<SavedAddress> _addresses = [];
  final List<AppNotification> _notifications = [];

  UserProfile user = UserProfile(
    name: 'ضيف مقوتي',
    phone: '',
    isVerified: false,
    walletBalance: 0,
    loyaltyPoints: 0,
  );

  bool isAuthenticated = false;
  bool isLoadingProducts = false;
  int currentTab = 0; // 0: الرئيسية, 1: المفضلة, 2: الأصناف, 3: الطلبات, 4: حسابي
  String selectedCity = AppConfig.supportedCities.first;
  String selectedCategory = 'الكل';
  String sortOption = 'الأحدث';
  String searchQuery = '';
  double deliveryFee = 1000;
  String appName = 'مقوتي';
  String appTagline = 'توصيل سريع .. من عندنا إليكم ..';
  String logoUrl = '';
  String heroBannerUrl = '';
  String primaryColorHex = '#0B7A3E';
  String announcementText = '';
  String supportWhatsapp = '+967770000000';
  bool maintenanceMode = false;
  double promoDiscount = 0;
  String? appliedPromoCode;

  List<Product> get products => _products;
  List<String> get categories => _categories;
  List<CartItem> get cart => _cart;
  List<CustomerOrder> get orders => _orders;
  List<WalletTransaction> get transactions => _transactions;
  List<SavedAddress> get addresses => _addresses;
  List<AppNotification> get notifications => _notifications;

  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.isRead).length;

  int get cartItemCount =>
      _cart.fold<int>(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _cart.fold<double>(0, (sum, item) => sum + item.totalPrice);

  double get total =>
      (subtotal + (_cart.isEmpty ? 0 : deliveryFee) - promoDiscount)
          .clamp(0, double.infinity);

  List<Product> get filteredProducts {
    final list = _products.where((p) {
      final matchesCategory =
          selectedCategory == 'الكل' || p.category == selectedCategory;
      final q = searchQuery.trim();
      final matchesSearch = q.isEmpty ||
          p.name.contains(q) ||
          p.origin.contains(q) ||
          p.category.contains(q);
      return matchesCategory && matchesSearch;
    }).toList();

    if (sortOption == 'الأقل سعراً') {
      list.sort((a, b) => a.price.compareTo(b.price));
    } else if (sortOption == 'الأعلى سعراً') {
      list.sort((a, b) => b.price.compareTo(a.price));
    } else if (sortOption == 'الأعلى تقييماً') {
      list.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return list;
  }

  List<Product> get favoriteProducts =>
      _products.where((p) => _favoriteIds.contains(p.id)).toList();

  bool isFavorite(String productId) => _favoriteIds.contains(productId);

  Future<void> refreshProducts() async {
    isLoadingProducts = true;
    notifyListeners();
    try {
      final settings = await _api.fetchAppSettings();
      if (settings != null) {
        appName = settings['app_name']?.toString() ?? appName;
        appTagline = settings['tagline']?.toString() ?? appTagline;
        logoUrl = settings['logo_url']?.toString() ?? logoUrl;
        heroBannerUrl = settings['hero_banner_url']?.toString() ?? heroBannerUrl;
        primaryColorHex = settings['primary_color']?.toString() ?? primaryColorHex;
        announcementText = settings['announcement_text']?.toString() ?? announcementText;
        supportWhatsapp = settings['support_whatsapp']?.toString() ?? supportWhatsapp;
        deliveryFee = (settings['default_delivery_fee'] as num?)?.toDouble() ?? deliveryFee;
        maintenanceMode = settings['maintenance_mode'] == true;
      }
      final cats = await _api.fetchCategories();
      final live = await _api.fetchProducts();
      _products = live;
      final uniqueCats = {'الكل', ...cats, ...live.map((e) => e.category)};
      _categories = uniqueCats.toList();
    } catch (_) {
      // keep current state when offline
    } finally {
      isLoadingProducts = false;
      notifyListeners();
    }
  }

  void completeWhatsAppLogin({required String phone, String name = 'عميل مقوتي'}) {
    user = UserProfile(
      name: name,
      phone: phone,
      isVerified: true,
      walletBalance: user.walletBalance,
      loyaltyPoints: user.loyaltyPoints,
    );
    isAuthenticated = true;
    currentTab = 0;
    notifyListeners();
    refreshProducts();
  }

  void logout() {
    isAuthenticated = false;
    user = UserProfile(
      name: 'ضيف مقوتي',
      phone: '',
      isVerified: false,
      walletBalance: 0,
      loyaltyPoints: 0,
    );
    notifyListeners();
  }

  void setTab(int index) {
    currentTab = index;
    notifyListeners();
  }

  void setCity(String city) {
    selectedCity = city;
    notifyListeners();
  }

  void setCategory(String category) {
    selectedCategory = category;
    notifyListeners();
  }

  void setSortOption(String option) {
    sortOption = option;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    notifyListeners();
  }

  void toggleFavorite(String productId) {
    if (_favoriteIds.contains(productId)) {
      _favoriteIds.remove(productId);
    } else {
      _favoriteIds.add(productId);
    }
    notifyListeners();
  }

  void addToCart(Product product, {String bundle = 'علاقة عادية', int qty = 1}) {
    final existingIdx = _cart.indexWhere(
      (item) => item.product.id == product.id && item.selectedBundle == bundle,
    );
    if (existingIdx >= 0) {
      _cart[existingIdx].quantity += qty;
    } else {
      _cart.add(CartItem(
        product: product,
        quantity: qty,
        selectedBundle: bundle,
      ));
    }
    notifyListeners();
  }

  void updateQuantity(int index, int delta) {
    if (index < 0 || index >= _cart.length) return;
    _cart[index].quantity += delta;
    if (_cart[index].quantity <= 0) {
      _cart.removeAt(index);
    }
    notifyListeners();
  }

  void removeFromCart(int index) {
    if (index < 0 || index >= _cart.length) return;
    _cart.removeAt(index);
    notifyListeners();
  }

  Future<bool> applyPromoCode(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) return false;
    final res = await _api.validateCoupon(normalized, subtotal);
    if (res != null && res['valid'] == true) {
      appliedPromoCode = normalized;
      promoDiscount = (res['discount'] as num?)?.toDouble() ?? 0;
      notifyListeners();
      return true;
    }
    return false;
  }

  void topUpWallet(double amount, String method) {
    user.walletBalance += amount;
    _transactions.insert(
      0,
      WalletTransaction(
        id: 't_${DateTime.now().millisecondsSinceEpoch}',
        title: 'طلب شحن رصيد',
        subtitle: 'عبر $method — بانتظار تأكيد الإدارة',
        amount: amount,
        isCredit: true,
        date: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  bool redeemPoints(int pointsToRedeem) {
    if (user.loyaltyPoints < pointsToRedeem || pointsToRedeem <= 0) {
      return false;
    }
    final cashValue = pointsToRedeem * 10.0;
    user.loyaltyPoints -= pointsToRedeem;
    user.walletBalance += cashValue;
    _transactions.insert(
      0,
      WalletTransaction(
        id: 't_${DateTime.now().millisecondsSinceEpoch}',
        title: 'استبدال نقاط الولاء',
        subtitle: 'استبدال $pointsToRedeem نقطة',
        amount: cashValue,
        isCredit: true,
        date: DateTime.now(),
      ),
    );
    notifyListeners();
    return true;
  }

  CustomerOrder placeOrder({
    required String address,
    required String paymentMethod,
  }) {
    final orderNum = '#MQ${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final orderSubtotal = subtotal;
    final orderTotal = total;

    if (paymentMethod == 'محفظة مقوتي' && user.walletBalance >= orderTotal) {
      user.walletBalance -= orderTotal;
      _transactions.insert(
        0,
        WalletTransaction(
          id: 't_${DateTime.now().millisecondsSinceEpoch}',
          title: 'دفع طلب $orderNum',
          subtitle: '${_cart.length} أصناف',
          amount: orderTotal,
          isCredit: false,
          date: DateTime.now(),
        ),
      );
    }

    final newOrder = CustomerOrder(
      id: 'ord_${DateTime.now().millisecondsSinceEpoch}',
      orderNumber: orderNum,
      items: _cart
          .map((e) => CartItem(
                product: e.product,
                quantity: e.quantity,
                selectedBundle: e.selectedBundle,
              ))
          .toList(),
      subtotal: orderSubtotal,
      deliveryFee: deliveryFee,
      discount: promoDiscount,
      total: orderTotal,
      status: OrderStatus.ordered,
      createdAt: DateTime.now(),
      address: address,
      paymentMethod: paymentMethod,
      etaMinutes: 25,
      driver: const Driver(
        id: 'pending',
        name: 'جاري تعيين مندوب...',
        phone: '',
        rating: 0,
        tripsCount: 0,
        vehicle: 'سيتم التحديث مباشرةً عند التعيين',
      ),
    );

    _orders.insert(0, newOrder);
    _cart.clear();
    promoDiscount = 0;
    appliedPromoCode = null;
    notifyListeners();
    return newOrder;
  }

  void addAddress(SavedAddress addr) {
    if (addr.isDefault) {
      for (final a in _addresses) {
        a.isDefault = false;
      }
    }
    _addresses.add(addr);
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (final n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }
}
