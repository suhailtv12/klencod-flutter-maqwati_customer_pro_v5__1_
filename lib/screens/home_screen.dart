import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_config.dart';
import '../providers/app_state.dart';
import '../services/location_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_dropdown.dart';
import '../widgets/maqwati_logo.dart';
import '../widgets/product_card.dart';
import 'cart_screen.dart';
import 'notifications_screen.dart';
import 'support_screen.dart';
import 'wallet_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final featured = state.products.take(6).toList();

    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.emerald,
        onRefresh: state.refreshProducts,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Top bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => state.setTab(4),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.softMint,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.emerald, width: 1.5),
                        ),
                        child: const Icon(Icons.person_rounded, color: AppColors.emerald),
                      ),
                    ),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (state.logoUrl.trim().isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(
                                state.logoUrl.trim(),
                                width: 32,
                                height: 32,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.eco_rounded,
                                  color: AppColors.emerald,
                                  size: 28,
                                ),
                              ),
                            )
                          else
                            const Icon(Icons.eco_rounded, color: AppColors.emerald, size: 28),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              state.appName.trim().isEmpty ? 'مقوتي' : state.appName,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                color: AppColors.deepForest,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Stack(
                          children: [
                            IconButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const NotificationsScreen(),
                                ),
                              ),
                              icon: const Icon(
                                Icons.notifications_rounded,
                                color: AppColors.deepForest,
                              ),
                            ),
                            if (state.unreadNotificationsCount > 0)
                              Positioned(
                                right: 8,
                                top: 8,
                                child: Container(
                                  width: 9,
                                  height: 9,
                                  decoration: const BoxDecoration(
                                    color: AppColors.danger,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        IconButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const CartScreen()),
                          ),
                          icon: const Icon(
                            Icons.shopping_bag_outlined,
                            color: AppColors.deepForest,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Animated City Selector Dropdown + Real GPS Auto-Detect
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: AnimatedMaqwatiDropdown<String>(
                        label: '',
                        hint: 'اختر مدينة التوصيل',
                        value: state.selectedCity,
                        items: AppConfig.supportedCities,
                        itemLabel: (c) => 'التوصيل إلى: $c',
                        prefixIcon: Icons.location_on_rounded,
                        onChanged: state.setCity,
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () async {
                        final loc = await LocationService.detectUserCity();
                        if (!context.mounted) return;
                        if (loc != null) {
                          state.setCity(loc.city);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('تم تحديد محافظتك تلقائياً: ${loc.city}'),
                              backgroundColor: AppColors.emerald,
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('يرجى تفعيل خدمة الموقع (GPS) ومنح الصلاحية'),
                            ),
                          );
                        }
                      },
                      child: Container(
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppColors.softMint,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.emerald.withOpacity(0.4)),
                        ),
                        child: const Icon(
                          Icons.my_location_rounded,
                          color: AppColors.emerald,
                          size: 22,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Live Announcement Banner from Admin Dashboard
            if (state.announcementText.trim().isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.limeAccent.withOpacity(0.22),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.limeAccent.withOpacity(0.6)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.campaign_rounded, color: AppColors.deepForest, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            state.announcementText.trim(),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.deepForest,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Hero Banner
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppColors.heroGradient,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.emerald.withOpacity(0.28),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.limeAccent,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'توصيل فوري • ${state.selectedCity}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.deepForest,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'توصيل سريع\nللقات اليمني\nإلى باب منزلك',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton.icon(
                              onPressed: () => state.setTab(2),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.deepForest,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                              ),
                              icon: const Icon(Icons.arrow_back_rounded, size: 16),
                              label: const Text(
                                'تصفح الأقسام',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Container(
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.delivery_dining_rounded, size: 60, color: Colors.white),
                              SizedBox(height: 4),
                              Text(
                                'تتبع مباشر LIVE',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Quick Actions
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _QuickTile(
                      icon: Icons.account_balance_wallet_rounded,
                      label: 'محفظتي',
                      color: AppColors.emerald,
                      bg: AppColors.softMint,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const WalletScreen()),
                      ),
                    ),
                    _QuickTile(
                      icon: Icons.radar_rounded,
                      label: 'تتبع مباشر',
                      color: AppColors.freshGreen,
                      bg: AppColors.softMint,
                      onTap: () => state.setTab(3),
                    ),
                    _QuickTile(
                      icon: Icons.local_offer_rounded,
                      label: 'أكواد الخصم',
                      color: AppColors.gold,
                      bg: AppColors.goldSoft,
                      onTap: () => state.setTab(2),
                    ),
                    _QuickTile(
                      icon: Icons.headset_mic_rounded,
                      label: 'الدعم',
                      color: AppColors.deepForest,
                      bg: AppColors.softMint,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SupportScreen()),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Section Title
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.eco_rounded, color: AppColors.emerald, size: 20),
                        SizedBox(width: 6),
                        Text(
                          'الأصناف المتاحة الآن',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppColors.deepForest,
                          ),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () => state.setTab(2),
                      child: const Text(
                        'عرض الكل',
                        style: TextStyle(color: AppColors.emerald, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (state.isLoadingProducts)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator(color: AppColors.emerald)),
                ),
              )
            else if (featured.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: const BoxDecoration(
                            color: AppColors.softMint,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.inventory_2_outlined, size: 32, color: AppColors.emerald),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'لا توجد منتجات وهمية — التطبيق جاهز للربط الحقيقي',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: AppColors.deepForest,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'أضف الأصناف والأسعار من لوحة التحكم الإدارية واربط رابط الخادم في AppConfig.apiBaseUrl لتظهر هنا مباشرةً.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.5),
                        ),
                        const SizedBox(height: 14),
                        OutlinedButton.icon(
                          onPressed: state.refreshProducts,
                          icon: const Icon(Icons.refresh_rounded, color: AppColors.emerald),
                          label: const Text('تحديث من الخادم'),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.78,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => ProductCard(product: featured[index]),
                    childCount: featured.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bg;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.bg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 78,
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Center(
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                  child: Icon(icon, color: color, size: 20),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.deepForest),
            ),
          ],
        ),
      ),
    );
  }
}
