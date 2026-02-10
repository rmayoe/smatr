import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:practae/di.dart';
import 'package:practae/routing/routes/route.dart';
import 'package:practae/shared/authentication/auth_service.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightGrey9,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Text('Settings', style: AppFonts.titleLarge(color: AppColors.text)),
              ),
            ),

            // Profile Card
            SliverToBoxAdapter(
              child: _ProfileCard(
                name: 'John Appleseed',
                email: 'john.appleseed@email.com',
                onTap: () {},
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // General Settings Group
            SliverToBoxAdapter(
              child: _SettingsGroup(
                children: [
                  _SettingsRow(
                    icon: CupertinoIcons.bell,
                    iconBackground: AppColors.coral,
                    title: 'Notifications',
                    onTap: () {},
                  ),
                  _SettingsRow(
                    icon: CupertinoIcons.paintbrush,
                    iconBackground: AppColors.purple,
                    title: 'Appearance',
                    onTap: () {},
                  ),
                  _SettingsRow(
                    icon: CupertinoIcons.lock,
                    iconBackground: AppColors.blue500,
                    title: 'Privacy',
                    onTap: () {},
                  ),
                ],
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // Support Group
            SliverToBoxAdapter(
              child: _SettingsGroup(
                children: [
                  _SettingsRow(
                    icon: CupertinoIcons.question_circle,
                    iconBackground: AppColors.green300,
                    title: 'Help & Support',
                    onTap: () {},
                  ),
                  _SettingsRow(
                    icon: CupertinoIcons.info_circle,
                    iconBackground: AppColors.gray300,
                    title: 'About',
                    onTap: () {},
                  ),
                ],
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // Sign Out Group
            SliverToBoxAdapter(
              child: _SettingsGroup(
                children: [
                  _SettingsRow(
                    icon: CupertinoIcons.square_arrow_right,
                    iconBackground: AppColors.appRed,
                    title: 'Sign Out',
                    isDestructive: true,
                    showChevron: false,
                    onTap: () async {
                      await gi<AuthService>().signOut();
                      if (context.mounted) {
                        context.go(AppRoute.onboarding.route());
                      }
                    },
                  ),
                ],
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final String name;
  final String email;
  final String? avatarUrl;
  final VoidCallback onTap;

  const _ProfileCard({
    required this.name,
    required this.email,
    this.avatarUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Avatar
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.lightGrey2,
                    shape: BoxShape.circle,
                    image: avatarUrl != null
                        ? DecorationImage(image: NetworkImage(avatarUrl!), fit: BoxFit.cover)
                        : null,
                  ),
                  child: avatarUrl == null
                      ? Center(
                          child: Text(
                            name.isNotEmpty ? name[0].toUpperCase() : '?',
                            style: AppFonts.titleLarge(color: AppColors.text02),
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                // Name & Email
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: AppFonts.titleMedium(color: AppColors.text)),
                      const SizedBox(height: 4),
                      Text(email, style: AppFonts.bodySmall(color: AppColors.text01)),
                    ],
                  ),
                ),
                Icon(CupertinoIcons.chevron_right, color: AppColors.text02, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final List<Widget> children;

  const _SettingsGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            for (int i = 0; i < children.length; i++) ...[
              children[i],
              if (i < children.length - 1)
                Padding(
                  padding: const EdgeInsets.only(left: 56),
                  child: Divider(height: 1, thickness: 0.5, color: AppColors.divider),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final Color iconBackground;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool isDestructive;
  final bool showChevron;
  final Widget? trailing;

  const _SettingsRow({
    required this.icon,
    required this.iconBackground,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.isDestructive = false,
    this.showChevron = true,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDestructive ? AppColors.appRed : AppColors.text;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Icon with colored background
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Icon(icon, size: 18, color: AppColors.white),
            ),
            const SizedBox(width: 12),
            // Title
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppFonts.bodyMedium(color: textColor)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: AppFonts.bodySmall(color: AppColors.text01)),
                  ],
                ],
              ),
            ),
            // Trailing widget or chevron
            if (trailing != null)
              trailing!
            else if (showChevron)
              Icon(CupertinoIcons.chevron_right, color: AppColors.text02, size: 18),
          ],
        ),
      ),
    );
  }
}

// Keep the old SettingsTile for backwards compatibility if needed elsewhere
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
