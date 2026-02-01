import 'package:flutter/material.dart';
import 'package:practae/features/home/sections/plan_section.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';

class AgentsScreen extends StatelessWidget {
  final VoidCallback onCreatePressed;

  const AgentsScreen({super.key, required this.onCreatePressed});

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
                child: Text('Plans', style: AppFonts.titleLarge(color: AppColors.text)),
              ),
            ),
            const PlanSection(),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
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
