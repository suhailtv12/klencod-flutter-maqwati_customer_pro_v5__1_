import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import 'order_tracking_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _selectedAddressIdx = 0;
  String _paymentMethod = 'محفظة مقوتي';

  final List<Map<String, dynamic>> _payments = const [
    {'name': 'محفظة مقوتي', 'icon': Icons.account_balance_wallet_rounded, 'sub': 'خصم فوري من الرصيد'},
    {'name': 'الدفع عند الاستلام', 'icon': Icons.payments_rounded, 'sub': 'نقداً للمندوب'},
    {'name': 'الكريمي جوال', 'icon': Icons.account_balance_rounded, 'sub': 'تحويل بنكي سريع'},
    {'name': 'محفظة جوالي / ون كاش', 'icon': Icons.phone_android_rounded, 'sub': 'الدفع الإلكتروني اليمني'},
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final addresses = state.addresses;

    return Scaffold(
      appBar: AppBar(title: const Text('إتمام الطلب')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'عنوان التوصيل',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.deepForest),
            ),
            const SizedBox(height: 10),
            ...List.generate(addresses.length, (i) {
              final addr = addresses[i];
              final selected = _selectedAddressIdx == i;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selected ? AppColors.emerald : AppColors.border,
                    width: selected ? 1.8 : 1,
                  ),
                ),
                child: RadioListTile<int>(
                  value: i,
                  groupValue: _selectedAddressIdx,
                  activeColor: AppColors.emerald,
                  onChanged: (v) => setState(() => _selectedAddressIdx = v ?? 0),
                  title: Text(
                    '${addr.label} — ${addr.city} (${addr.district})',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(addr.details),
                ),
              );
            }),
            const SizedBox(height: 18),
            const Text(
              'طريقة الدفع',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.deepForest),
            ),
            const SizedBox(height: 10),
            ..._payments.map((p) {
              final name = p['name'] as String;
              final selected = _paymentMethod == name;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selected ? AppColors.emerald : AppColors.border,
                    width: selected ? 1.8 : 1,
                  ),
                ),
                child: RadioListTile<String>(
                  value: name,
                  groupValue: _paymentMethod,
                  activeColor: AppColors.emerald,
                  onChanged: (v) => setState(() => _paymentMethod = v ?? name),
                  secondary: Icon(p['icon'] as IconData, color: AppColors.emerald),
                  title: Text(name, style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(
                    name == 'محفظة مقوتي'
                        ? 'الرصيد المتاح: ${formatYer(state.user.walletBalance)}'
                        : p['sub'] as String,
                  ),
                ),
              );
            }),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () {
                final addr = addresses[_selectedAddressIdx];
                final order = state.placeOrder(
                  address: '${addr.city} - ${addr.district} - ${addr.details}',
                  paymentMethod: _paymentMethod,
                );
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderTrackingScreen(order: order),
                  ),
                  (route) => route.isFirst,
                );
              },
              child: Text('تأكيد الطلب • ${formatYer(state.total)}'),
            ),
          ),
        ),
      ),
    );
  }
}
