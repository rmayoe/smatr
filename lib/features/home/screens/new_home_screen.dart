import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:practae/features/home/blocs/todays_bloc/todays_bloc.dart';
import 'package:practae/features/home/screens/agents_screen.dart';
import 'package:practae/features/home/screens/feeds_screen.dart';
import 'package:practae/features/home/screens/settings_screen.dart';
import 'package:practae/routing/routes/route.dart';

class NewHomeScreen extends StatefulWidget {
  const NewHomeScreen({super.key});

  @override
  State<NewHomeScreen> createState() => _NewHomeScreenState();
}

class _NewHomeScreenState extends State<NewHomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TodaysBloc(),
      child: AdaptiveScaffold(
        bottomNavigationBar: AdaptiveBottomNavigationBar(
          useNativeBottomBar: true,
          items: [
            AdaptiveNavigationDestination(icon: 'rectangle.stack', label: 'Feeds'),
            AdaptiveNavigationDestination(icon: 'person.2', label: 'Agents'),
            AdaptiveNavigationDestination(icon: 'gearshape', label: 'Settings'),
          ],
          selectedIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
        ),
        body: IndexedStack(
          index: _selectedIndex,
          children: [
            FeedsScreen(onCreatePressed: () => context.push(AppRoute.chat.route())),
            AgentsScreen(onCreatePressed: () => context.push(AppRoute.chat.route())),
            const SettingsScreen(),
          ],
        ),
      ),
    );
  }
}
