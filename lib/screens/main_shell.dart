import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_nav_bar.dart';
import 'cart_screen.dart';
import 'categories_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    final pages = const [
      HomeScreen(),
      FavoritesScreen(),
      CategoriesScreen(),
      OrdersScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: state.currentTab,
        children: pages,
      ),
      floatingActionButton: state.cartItemCount > 0 && state.currentTab != 4
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartScreen()),
                );
              },
              backgroundColor: AppColors.deepForest,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.shopping_cart_rounded),
              label: Text(
                'السلة (${state.cartItemCount})',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            )
          : null,
      bottomNavigationBar: MaqwatiBottomNavBar(
        currentIndex: state.currentTab,
        onTap: state.setTab,
      ),
    );
  }
}
