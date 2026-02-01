import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:practae/features/home/sections/today_section.dart';
import 'package:practae/routing/routes/route.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';

class FeedsScreen extends StatelessWidget {
  final VoidCallback onCreatePressed;

  const FeedsScreen({super.key, required this.onCreatePressed});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                    child: Text('Today', style: AppFonts.titleLarge(color: AppColors.text)),
                  ),
                ),
                const TodaySection(),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
            Positioned(
              left: 16,
              bottom: 16,
              child: _DebugButton(onTap: () => context.push(AppRoute.databaseViewer.route())),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: onCreatePressed,
        backgroundColor: AppColors.coral,
        elevation: 4,
        child: const Icon(Icons.add_rounded, color: AppColors.white, size: 28),
      ),
    );
  }
}

class _DebugButton extends StatelessWidget {
  final VoidCallback onTap;

  const _DebugButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: AppColors.gray50.withOpacity(0.5),
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Icon(Icons.storage_rounded, size: 16, color: AppColors.darkGray6),
      ),
    );
  }
}
