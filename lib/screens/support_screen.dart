import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final faqs = const [
      {'q': 'كم يستغرق توصيل الطلب؟', 'a': 'يصل الطلب عادةً خلال 15 إلى 25 دقيقة داخل أحياء المدينة الرئيسية.'},
      {'q': 'كيف يمكنني شحن محفظة مقوتي؟', 'a': 'عبر الكريمي جوال أو محفظة جوالي أو ون كاش من داخل شاشة محفظتي.'},
      {'q': 'هل القات مضمون الطزاجة؟', 'a': 'نعم، جميع الأصناف قطف اليوم وتُغلف بحافظات رطوبة لضمان وصولها طازجة.'},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('الدعم والمساعدة')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              children: [
                Icon(Icons.support_agent_rounded, color: Colors.white, size: 46),
                SizedBox(height: 8),
                Text(
                  'فريق مقوتي معك على مدار الساعة',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900),
                ),
                SizedBox(height: 4),
                Text(
                  'واتساب: +967 770 000 111  |  اتصال مباشر: 8001234',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'الأسئلة الشائعة',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.deepForest),
          ),
          const SizedBox(height: 10),
          ...faqs.map((f) => Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: AppColors.border),
                ),
                child: ExpansionTile(
                  title: Text(f['q']!, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  children: [
                    Text(f['a']!, style: const TextStyle(color: AppColors.textSecondary, height: 1.5)),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
