import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:practae/features/home/blocs/todays_bloc/todays_bloc.dart';
import 'package:practae/features/home/sections/agent_section.dart';
import 'package:practae/features/home/sections/today_section.dart';
import 'package:practae/routing/routes/route.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TodaysBloc(),
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  // Tab Chips Row (centered)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _TabChip(
                            label: 'Today',
                            isSelected: _selectedTabIndex == 0,
                            onTap: () => setState(() => _selectedTabIndex = 0),
                          ),
                          const SizedBox(width: 10),
                          _TabChip(
                            label: 'Agents',
                            isSelected: _selectedTabIndex == 1,
                            onTap: () => setState(() => _selectedTabIndex = 1),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Tab Content
                  if (_selectedTabIndex == 0) const TodaySection() else const AgentSection(),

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
          onPressed: () => context.push(AppRoute.chat.route()),
          backgroundColor: AppColors.coral,
          elevation: 4,
          child: const Icon(Icons.add_rounded, color: AppColors.white, size: 28),
        ),
      ),
    );
  }
}

// Tab Chip Widget
class _TabChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabChip({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFF302F2F) : Color(0xFFF3F3F3),
          borderRadius: BorderRadius.circular(30),
          border: isSelected ? null : Border.all(color: Color(0xFFF1F1F1), width: 1),
        ),
        child: Text(
          label,
          style: AppFonts.bodySmall(
            fontWeight: FontWeight.w600,
            color: isSelected ? AppColors.white : AppColors.text03,
          ),
        ),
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
