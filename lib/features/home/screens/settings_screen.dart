import 'package:flutter/material.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Text('Settings', style: AppFonts.titleLarge(color: AppColors.text)),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    SettingsTile(
                      icon: Icons.person_outline_rounded,
                      title: 'Account',
                      onTap: () {},
                    ),
                    SettingsTile(
                      icon: Icons.notifications_outlined,
                      title: 'Notifications',
                      onTap: () {},
                    ),
                    SettingsTile(
                      icon: Icons.color_lens_outlined,
                      title: 'Appearance',
                      onTap: () {},
                    ),
                    SettingsTile(icon: Icons.lock_outline_rounded, title: 'Privacy', onTap: () {}),
                    SettingsTile(
                      icon: Icons.help_outline_rounded,
                      title: 'Help & Support',
                      onTap: () {},
                    ),
                    SettingsTile(icon: Icons.info_outline_rounded, title: 'About', onTap: () {}),
                    const SizedBox(height: 24),
                    SettingsTile(
                      icon: Icons.logout_rounded,
                      title: 'Sign Out',
                      isDestructive: true,
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }
}

class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isDestructive;

  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? Colors.red : AppColors.text;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: (isDestructive ? Colors.red : AppColors.gray50).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 22, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(title, style: AppFonts.bodyMedium(color: color)),
            ),
            Icon(Icons.chevron_right_rounded, color: AppColors.text02, size: 24),
          ],
        ),
      ),
    );
  }
}
