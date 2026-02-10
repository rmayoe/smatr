import 'dart:io';

import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:practae/di.dart';
import 'package:practae/features/home/blocs/feeds_bloc/feeds_bloc.dart';
import 'package:practae/features/home/blocs/post_interaction_cubit/post_interaction_cubit.dart';
import 'package:practae/features/home/screens/agents_screen.dart';
import 'package:practae/features/home/screens/feeds_screen.dart';
import 'package:practae/features/home/screens/settings_screen.dart';
import 'package:practae/routing/routes/route.dart';
import 'package:practae/shared/data/repositories/post_interaction_repository.dart';
import 'package:practae/shared/data/repositories/post_repository.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/features/home/widgets/create_agent_popup.dart';

class NewHomeScreen extends StatefulWidget {
  final bool showCreateAgentPopup;

  const NewHomeScreen({super.key, this.showCreateAgentPopup = false});

  @override
  State<NewHomeScreen> createState() => _NewHomeScreenState();
}

class _NewHomeScreenState extends State<NewHomeScreen> {
  int _selectedIndex = 0;

  bool get _isIOS => !kIsWeb && Platform.isIOS;

  @override
  void initState() {
    super.initState();
    if (widget.showCreateAgentPopup) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CreateAgentPopup.show(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = IndexedStack(
      index: _selectedIndex,
      children: [
        const FeedsScreen(),
        AgentsScreen(onCreatePressed: () => context.push(AppRoute.agentCreation.route())),
        const SettingsScreen(),
      ],
    );

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => FeedsBloc(postRepository: gi<PostRepository>())),
        BlocProvider(
          create: (context) => PostInteractionCubit(repository: gi<PostInteractionRepository>()),
        ),
      ],
      child: _isIOS
          ? AdaptiveScaffold(
              minimizeBehavior: TabBarMinimizeBehavior.never,
              bottomNavigationBar: AdaptiveBottomNavigationBar(
                useNativeBottomBar: true,
                items: [
                  AdaptiveNavigationDestination(icon: 'rectangle.stack', label: 'Feeds'),
                  AdaptiveNavigationDestination(icon: 'person.2', label: 'Agents'),
                  AdaptiveNavigationDestination(icon: 'gearshape', label: 'Profile'),
                ],
                selectedIndex: _selectedIndex,
                onTap: (index) {
                  setState(() {
                    _selectedIndex = index;
                  });
                },
              ),
              body: body,
            )
          : Scaffold(
              body: Stack(
                children: [
                  body,
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Center(
                      child: _NonIosBottomNavBar(
                        selectedIndex: _selectedIndex,
                        onTap: (index) {
                          setState(() {
                            _selectedIndex = index;
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _NonIosBottomNavBar extends StatelessWidget {
  const _NonIosBottomNavBar({required this.selectedIndex, required this.onTap});

  final int selectedIndex;
  final ValueChanged<int> onTap;

  static const _fillColor = Color(0xFFF7F7F7);
  static const _strokeColor = Color(0xFFF0F0F0);
  static const _selectedBgColor = Color(0xFFE2E2E2);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        child: Container(
          decoration: BoxDecoration(
            color: _fillColor,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: _strokeColor, width: 1),
          ),
          padding: const EdgeInsets.all(3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _NavItem(
                icon: Icons.dynamic_feed_outlined,
                label: 'Feeds',
                isSelected: selectedIndex == 0,
                onTap: () => onTap(0),
                selectedBgColor: _selectedBgColor,
              ),
              const SizedBox(width: 10),
              _NavItem(
                icon: Icons.people_outline,
                label: 'Agents',
                isSelected: selectedIndex == 1,
                onTap: () => onTap(1),
                selectedBgColor: _selectedBgColor,
              ),
              const SizedBox(width: 10),
              _NavItem(
                icon: Icons.settings_outlined,
                label: 'Profile',
                isSelected: selectedIndex == 2,
                onTap: () => onTap(2),
                selectedBgColor: _selectedBgColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.selectedBgColor,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color selectedBgColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        height: 54,
        width: 74,

        duration: const Duration(milliseconds: 200),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? selectedBgColor : Colors.transparent,
          borderRadius: BorderRadius.circular(40),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: Colors.black87),
            const SizedBox(width: 8),
            Text(label, style: AppFonts.bodySmall()),
          ],
        ),
      ),
    );
  }
}
