import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_dropdown.dart';
import '../widgets/product_card.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final items = state.filteredProducts;

    return SafeArea(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            color: AppColors.surface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'الأقسام والأصناف',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppColors.deepForest,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  onChanged: state.setSearchQuery,
                  decoration: const InputDecoration(
                    hintText: 'ابحث باسم الصنف أو المنشأ...',
                    prefixIcon: Icon(Icons.search_rounded, color: AppColors.emerald),
                    filled: true,
                    fillColor: AppColors.background,
                  ),
                ),
                const SizedBox(height: 10),
                AnimatedMaqwatiDropdown<String>(
                  label: '',
                  hint: 'ترتيب الأصناف',
                  value: state.sortOption,
                  items: const ['الأحدث', 'الأقل سعراً', 'الأعلى سعراً', 'الأعلى تقييماً'],
                  itemLabel: (o) => 'ترتيب حسب: $o',
                  prefixIcon: Icons.sort_rounded,
                  onChanged: state.setSortOption,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: state.categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = state.categories[index];
                      final isSelected = state.selectedCategory == cat;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: isSelected,
                        onSelected: (_) => state.setCategory(cat),
                        selectedColor: AppColors.emerald,
                        backgroundColor: AppColors.softMint,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: isSelected ? Colors.white : AppColors.deepForest,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.storefront_outlined, size: 64, color: AppColors.border),
                          const SizedBox(height: 12),
                          Text(
                            state.products.isEmpty
                                ? 'لا توجد أصناف مضافة بعد من لوحة التحكم'
                                : 'لا توجد نتائج مطابقة للبحث في قسم ${state.selectedCategory}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.78,
                    ),
                    itemCount: items.length,
                    itemBuilder: (_, index) => ProductCard(product: items[index]),
                  ),
          ),
        ],
      ),
    );
  }
}
