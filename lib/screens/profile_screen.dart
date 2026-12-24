import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import 'addresses_screen.dart';
import 'notifications_screen.dart';
import 'onboarding_screen.dart';
import 'support_screen.dart';
import 'wallet_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.user;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 30),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 40),
                const Text(
                  'حسابي',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppColors.deepForest,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SupportScreen()),
                    );
                  },
                  icon: const Icon(Icons.settings_outlined, color: AppColors.deepForest),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: AppColors.softMint,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.emerald, width: 2.5),
              ),
              child: const Icon(Icons.person_rounded, size: 50, color: AppColors.emerald),
            ),
            const SizedBox(height: 12),
            Text(
              user.name,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: AppColors.deepForest,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  user.phone,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (user.isVerified) ...[
                  const SizedBox(width: 6),
                  const Icon(Icons.verified_rounded, color: AppColors.emerald, size: 18),
                ],
              ],
            ),
            const SizedBox(height: 22),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _MenuTile(
                    icon: Icons.shopping_bag_outlined,
                    title: 'طلباتي',
                    onTap: () => state.setTab(3),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _MenuTile(
                    icon: Icons.account_balance_wallet_outlined,
                    title: 'محفظتي (${formatYer(user.walletBalance)})',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const WalletScreen()),
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _MenuTile(
                    icon: Icons.location_on_outlined,
                    title: 'عناويني',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AddressesScreen()),
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _MenuTile(
                    icon: Icons.notifications_none_rounded,
                    title: 'الإشعارات',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _MenuTile(
                    icon: Icons.headset_mic_outlined,
                    title: 'الدعم والمساعدة',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SupportScreen()),
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _MenuTile(
                    icon: Icons.info_outline_rounded,
                    title: 'عن التطبيق',
                    onTap: () {
                      showAboutDialog(
                        context: context,
                        applicationName: 'مقوتي | MAQWATI',
                        applicationVersion: '1.0.0',
                        children: const [
                          Text('توصيل سريع .. من عندنا إليكم ..'),
                        ],
                      );
                    },
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _MenuTile(
                    icon: Icons.logout_rounded,
                    title: 'تسجيل الخروج',
                    color: AppColors.danger,
                    onTap: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
                        (_) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color? color;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.title,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.deepForest;
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: c),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.w800, color: c, fontSize: 14),
      ),
      trailing: Icon(Icons.chevron_left_rounded, color: c.withOpacity(0.6)),
    );
  }
}
