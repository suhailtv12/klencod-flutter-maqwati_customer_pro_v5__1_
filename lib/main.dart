import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'providers/app_state.dart';
import 'screens/onboarding_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MaqwatiCustomerApp());
}

Color parseBrandColor(String hex) {
  final clean = hex.replaceAll('#', '').trim();
  if (clean.length == 6) {
    final val = int.tryParse('FF$clean', radix: 16);
    if (val != null) return Color(val);
  }
  return AppColors.emerald;
}

class MaqwatiCustomerApp extends StatelessWidget {
  const MaqwatiCustomerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      // جلب إعدادات الهوية والشعار والأقسام والمنتجات مباشرةً من لوحة التحكم عند فتح التطبيق
      create: (_) => AppState()..refreshProducts(),
      child: Consumer<AppState>(
        builder: (context, state, _) {
          final brandColor = parseBrandColor(state.primaryColorHex);
          return MaterialApp(
            title: state.appName.isEmpty ? 'مقوتي' : state.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme.copyWith(
              colorScheme: AppTheme.lightTheme.colorScheme.copyWith(
                primary: brandColor,
              ),
            ),
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, child) {
              return Directionality(
                textDirection: TextDirection.rtl,
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: state.maintenanceMode
                ? _MaintenanceScreen(
                    appName: state.appName,
                    primaryColor: brandColor,
                    onRetry: state.refreshProducts,
                  )
                : const OnboardingScreen(),
          );
        },
      ),
    );
  }
}

class _MaintenanceScreen extends StatelessWidget {
  final String appName;
  final Color primaryColor;
  final Future<void> Function() onRetry;

  const _MaintenanceScreen({
    required this.appName,
    required this.primaryColor,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F7),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.build_circle_rounded, size: 72, color: primaryColor),
              const SizedBox(height: 16),
              Text(
                '$appName في صيانة سريعة',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'نعمل على تحسين الخدمة حالياً، يرجى المحاولة بعد قليل.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54, fontSize: 14),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
                icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                label: const Text(
                  'إعادة المحاولة',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}