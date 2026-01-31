# Database Viewer Feature Plan

## Overview
Create a debug/developer screen that displays the contents of the Hive database. A small button will be added to the bottom-left corner of the home screen to navigate to this database viewer.

## AI-DESC Comments Found
- None found in relevant files

## Files to Create/Modify

### 1. New Files to Create

#### `lib/features/debug/screens/database_viewer_screen.dart`
- Main screen that displays all Hive boxes and their contents
- Shows a list of all registered boxes (practae, learnPlan, etc.)
- Expandable cards to view contents of each box
- JSON-like display of stored entities

#### `lib/routing/routes/database_viewer_route.dart`
- Route definition for the database viewer screen
- Part of the routing system

### 2. Files to Modify

#### `lib/features/home/screens/home_screen.dart`
- Add a small debug button in the bottom-left corner using a Stack widget

#### `lib/routing/routes/route.dart`
- Add part directive for the new route file
- Add static getter for DatabaseViewerRoute

#### `lib/routing/app_routes.dart`
- Register the new database viewer route

---

## Pseudo Code

### 1. `lib/features/debug/screens/database_viewer_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:practae/shared/utils/app_colors.dart';
// ... other imports

class DatabaseViewerScreen extends StatefulWidget {
  const DatabaseViewerScreen({super.key});
  
  @override
  State<DatabaseViewerScreen> createState() => _DatabaseViewerScreenState();
}

class _DatabaseViewerScreenState extends State<DatabaseViewerScreen> {
  // List of box names to display
  final List<String> _boxNames = ['practae', 'learnPlan'];
  
  // Map to store loaded box data
  Map<String, List<MapEntry<dynamic, dynamic>>> _boxData = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBoxData();
  }

  Future<void> _loadBoxData() async {
    // Load data from each box
    // ... loading logic
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text('Database Viewer'),
        backgroundColor: AppColors.darkGray6,
        // ...
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : ListView.builder(
            // ... list of _BoxCard widgets for each box
          ),
    );
  }
}

class _BoxCard extends StatefulWidget {
  final String boxName;
  final List<MapEntry<dynamic, dynamic>> entries;
  // ...
}

class _BoxCardState extends State<_BoxCard> {
  bool _isExpanded = false;
  
  @override
  Widget build(BuildContext context) {
    return Card(
      // Expandable card showing box name and entry count
      // When expanded, show all entries as JSON-like text
      // ...
    );
  }
}

class _EntryTile extends StatelessWidget {
  final dynamic entryKey;
  final dynamic entryValue;
  // Display key-value pair with proper formatting
  // ...
}
```

### 2. `lib/routing/routes/database_viewer_route.dart`

```dart
part of 'route.dart';

class DatabaseViewerRoute extends AppRoute {
  const DatabaseViewerRoute() : super('/database-viewer', name: 'database-viewer');

  @override
  Page<dynamic> pageBuilder(BuildContext context, GoRouterState state) {
    return appPageTransition(
      context: context,
      state: state,
      child: const DatabaseViewerScreen(),
    );
  }
}
```

### 3. Modify `lib/routing/routes/route.dart`

```dart
// Add at top with other part directives
part 'database_viewer_route.dart';

// Add import for the screen
import 'package:practae/features/debug/screens/database_viewer_screen.dart';

// Add in AppRoute class with other static getters
static DatabaseViewerRoute get databaseViewer => const DatabaseViewerRoute();
```

### 4. Modify `lib/routing/app_routes.dart`

```dart
// Add in routes list
AppRoute.databaseViewer.toGoRoute(),
```

### 5. Modify `lib/features/home/screens/home_screen.dart`

```dart
// Wrap body content in Stack and add positioned debug button
body: SafeArea(
  child: Stack(
    children: [
      CustomScrollView(
        // ... existing content
      ),
      // Small debug button in bottom-left corner
      Positioned(
        left: 16,
        bottom: 16,
        child: _DebugButton(
          onTap: () => context.push(AppRoute.databaseViewer.route()),
        ),
      ),
    ],
  ),
),

// Add new private widget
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
        child: const Icon(
          Icons.storage_rounded,
          size: 16,
          color: AppColors.darkGray6,
        ),
      ),
    );
  }
}
```

---

## Expected Behavior

1. **Home Screen**: Small, subtle button (32x32) in bottom-left corner with a storage icon
2. **Navigation**: Tapping the button navigates to the Database Viewer screen
3. **Database Viewer Screen**:
   - Shows app bar with "Database Viewer" title and back button
   - Lists all Hive boxes as expandable cards
   - Each card shows box name and entry count
   - Expanding a card reveals all stored entries with their keys and values
   - Values are displayed in a readable JSON-like format

## Edge Cases

- Empty boxes should display "No entries" message
- Handle boxes that haven't been opened yet
- Long values should be truncated with option to expand
- Handle null values gracefully
