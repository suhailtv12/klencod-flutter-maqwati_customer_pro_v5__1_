import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_profile.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});

  void _showAddDialog(BuildContext context) {
    final labelCtrl = TextEditingController();
    final cityCtrl = TextEditingController(text: 'عدن');
    final distCtrl = TextEditingController();
    final detailsCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('إضافة عنوان جديد', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            TextField(controller: labelCtrl, decoration: const InputDecoration(hintText: 'اسم العنوان (المنزل، الديوان...)')),
            const SizedBox(height: 10),
            TextField(controller: cityCtrl, decoration: const InputDecoration(hintText: 'المدينة')),
            const SizedBox(height: 10),
            TextField(controller: distCtrl, decoration: const InputDecoration(hintText: 'المديرية / الحي')),
            const SizedBox(height: 10),
            TextField(controller: detailsCtrl, decoration: const InputDecoration(hintText: 'تفاصيل إضافية (معلم قريب)')),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                if (labelCtrl.text.trim().isEmpty) return;
                context.read<AppState>().addAddress(
                      SavedAddress(
                        id: 'a_${DateTime.now().millisecondsSinceEpoch}',
                        label: labelCtrl.text.trim(),
                        city: cityCtrl.text.trim(),
                        district: distCtrl.text.trim(),
                        details: detailsCtrl.text.trim(),
                      ),
                    );
                Navigator.pop(ctx);
              },
              child: const Text('حفظ العنوان'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final addresses = context.watch<AppState>().addresses;

    return Scaffold(
      appBar: AppBar(title: const Text('عناويني')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
        backgroundColor: AppColors.emerald,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_location_alt_rounded),
        label: const Text('إضافة عنوان'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: addresses.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final a = addresses[index];
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: a.isDefault ? AppColors.emerald : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on_rounded, color: AppColors.emerald, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${a.label} — ${a.city} (${a.district})',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        a.details,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                if (a.isDefault)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.softMint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'افتراضي',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.emerald),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
