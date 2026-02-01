import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/material.dart';

class DemoBottomBar extends StatefulWidget {
  const DemoBottomBar({super.key});

  @override
  State<DemoBottomBar> createState() => _DemoBottomBarState();
}

class _DemoBottomBarState extends State<DemoBottomBar> {
  int _selectedIndex = 1;

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      bottomNavigationBar: AdaptiveBottomNavigationBar(
        useNativeBottomBar: true,
        items: [
          AdaptiveNavigationDestination(icon: 'rectangle.stack', label: 'Feeds'),
          AdaptiveNavigationDestination(icon: 'person.2', label: 'Agents'),
          AdaptiveNavigationDestination(icon: 'person.crop.circle', label: 'Profile'),
        ],
        selectedIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
      body: Center(
        child: Text(
          _getPageTitle(),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  String _getPageTitle() {
    switch (_selectedIndex) {
      case 0:
        return 'Feeds';
      case 1:
        return 'Agents';
      case 2:
        return 'Profile';
      default:
        return '';
    }
  }
}
