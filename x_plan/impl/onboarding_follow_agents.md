# Onboarding & Follow Agents Feature

## Overview
This feature updates the onboarding flow with proper project description, adds a "Sign in Later" option, implements a standalone "Follow Your Agents" screen after sign-in, and shows a popup to create the first agent after following 5+ agents.

## Current State
- Onboarding screen has generic placeholder text ("Sync across devices easily")
- Sign-in screen has "Skip" button that signs in anonymously
- No standalone follow agents screen exists
- No first-agent creation popup exists

## Requirements
1. **Onboarding Screen**: Update text to describe Practae project properly
2. **Sign-in Screen**: Change "Skip" to "Sign in Later" with same anonymous sign-in functionality
3. **Follow Your Agents Screen**: Standalone screen using `RecommendedAgentData` with `AgentCard`-like UI
   - User must follow minimum 5 agents
   - "Next" button appears only after 5+ agents selected
4. **Home Screen Popup**: Show popup "While your agents are loading, create your first agent" with action to create agent screen

---

## Files to Create/Modify

### 1. Create: `lib/features/onboarding/screens/follow_agents_screen.dart`
### 2. Modify: `lib/features/onboarding/screens/onboarding_screen.dart`
### 3. Modify: `lib/features/auth/screens/sign_in_screen.dart`
### 4. Create: `lib/routing/routes/follow_agents_route.dart`
### 5. Modify: `lib/routing/routes/route.dart`
### 6. Create: `lib/features/home/widgets/create_agent_popup.dart`
### 7. Modify: `lib/features/home/screens/new_home_screen.dart`

---

## Pseudo Code

### 1. `lib/features/onboarding/screens/onboarding_screen.dart`

**Update onboarding text to describe Practae:**

```dart
// Replace current placeholder text with Practae description
final String mainText1 = 'Discover Your Personal AI Agents';
final String subText1 = 'Create intelligent agents that curate content\njust for you';

final String mainText2 = 'Learn & Grow with AI';
final String subText2 = 'Get personalized feeds, insights, and content\ntailored to your interests';
```

### 2. `lib/features/auth/screens/sign_in_screen.dart`

**Change "Skip" to "Sign in Later":**

```dart
// In the Positioned widget at top right
Positioned(
  top: 40,
  right: 10,
  child: TextButton(
    onPressed: () => authBloc.signInAnonymously(),
    child: const Text(
      'Sign in Later',  // Changed from 'Skip'
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.darkGray6,
      ),
    ),
  ),
),
```

**Update navigation on successful auth to go to follow agents screen:**

```dart
// In BlocListener
listener: (context, state) {
  if (state.status == CubitStatus.error) {
    setState(() {
      errorMessage = state.errorMessage;
    });
  } else if (state.status == CubitStatus.success &&
      state.authStatus == AuthStatus.authenticated) {
    context.replace(AppRoute.followAgents.route());  // Changed from home
  }
},
```

### 3. `lib/features/onboarding/screens/follow_agents_screen.dart` (NEW)

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:practae/features/agent/blocs/agent_bloc.dart';
import 'package:practae/features/agent/data/recommended_agents_data.dart';
import 'package:practae/routing/routes/route.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';

class FollowAgentsScreen extends StatefulWidget {
  const FollowAgentsScreen({super.key});

  @override
  State<FollowAgentsScreen> createState() => _FollowAgentsScreenState();
}

class _FollowAgentsScreenState extends State<FollowAgentsScreen> {
  final Set<int> _selectedIndices = {};
  static const int _minRequired = 5;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Follow Your Agents', style: AppFonts.heading2(...)),
                  const SizedBox(height: 8),
                  Text(
                    'Select at least $_minRequired agents to personalize your experience',
                    style: AppFonts.bodySmall(color: AppColors.text01),
                  ),
                  const SizedBox(height: 8),
                  // Progress indicator
                  Text(
                    '${_selectedIndices.length}/$_minRequired selected',
                    style: AppFonts.bodySmall(
                      color: _selectedIndices.length >= _minRequired 
                        ? AppColors.green 
                        : AppColors.text01,
                    ),
                  ),
                ],
              ),
            ),
            
            // Agent list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: recommendedAgents.length,
                itemBuilder: (context, index) {
                  final agent = recommendedAgents[index];
                  final isSelected = _selectedIndices.contains(index);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _FollowAgentCard(
                      data: agent,
                      isSelected: isSelected,
                      onTap: () => _toggleSelection(index),
                    ),
                  );
                },
              ),
            ),
            
            // Next button (only visible when >= 5 selected)
            if (_selectedIndices.length >= _minRequired)
              Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _onNextPressed,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.coral,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text('Next', style: AppFonts.bodyMedium(color: AppColors.white)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _toggleSelection(int index) {
    setState(() {
      if (_selectedIndices.contains(index)) {
        _selectedIndices.remove(index);
      } else {
        _selectedIndices.add(index);
      }
    });
  }

  void _onNextPressed() {
    // Create all selected agents
    final agentBloc = context.read<AgentBloc>();
    for (final index in _selectedIndices) {
      agentBloc.createFromRecommended(recommendedAgents[index]);
    }
    // Navigate to home with popup flag
    context.replace(AppRoute.home.route(), extra: {'showCreateAgentPopup': true});
  }
}

class _FollowAgentCard extends StatelessWidget {
  final RecommendedAgentData data;
  final bool isSelected;
  final VoidCallback onTap;

  const _FollowAgentCard({
    required this.data,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.coral : Colors.grey.shade200,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Agent icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: AppColors.coral.withOpacity(0.1),
              ),
              child: Icon(Icons.auto_awesome, color: AppColors.coral, size: 20),
            ),
            const SizedBox(width: 12),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data.title, style: AppFonts.bodySmall().copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(data.agentName, style: AppFonts.bodyXS(color: AppColors.text01)),
                  const SizedBox(height: 8),
                  Text(
                    data.summaryText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.bodySmall(color: AppColors.text01),
                  ),
                ],
              ),
            ),
            // Selection indicator
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.coral : Colors.transparent,
                border: Border.all(
                  color: isSelected ? AppColors.coral : Colors.grey.shade300,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 16)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
```

### 4. `lib/routing/routes/follow_agents_route.dart` (NEW)

```dart
part of 'route.dart';

class FollowAgentsRoute extends AppRoute {
  const FollowAgentsRoute()
      : super(
          '/follow_agents',
          name: 'FollowAgents',
        );

  @override
  Page<dynamic> pageBuilder(BuildContext context, GoRouterState state) =>
      buildPageWithAnimation(
        context: context,
        state: state,
        child: BlocProvider(
          create: (_) => gi<AgentBloc>()..loadAgents(),
          child: const FollowAgentsScreen(),
        ),
      );

  @override
  String route() => path;
}
```

### 5. `lib/routing/routes/route.dart`

**Add new part and route getter:**

```dart
// Add import for follow agents screen
import 'package:practae/features/onboarding/screens/follow_agents_screen.dart';

// Add part directive
part 'follow_agents_route.dart';

// In AppRoute class, add route getter
static FollowAgentsRoute get followAgents => const FollowAgentsRoute();
```

### 6. `lib/features/home/widgets/create_agent_popup.dart` (NEW)

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:practae/routing/routes/route.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';

class CreateAgentPopup extends StatelessWidget {
  const CreateAgentPopup({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => const CreateAgentPopup(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.coral.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome, color: AppColors.coral, size: 30),
            ),
            const SizedBox(height: 16),
            // Title
            Text(
              'While your agents are loading...',
              style: AppFonts.bodyMedium(color: AppColors.text).copyWith(fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            // Subtitle
            Text(
              'Create your first custom agent',
              style: AppFonts.bodySmall(color: AppColors.text01),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            // Action button
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  context.push(AppRoute.agentCreation.route());
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.coral,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  'Create Agent',
                  style: AppFonts.bodySmall(color: AppColors.white).copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Skip button
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Maybe Later',
                style: AppFonts.bodySmall(color: AppColors.text01),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

### 7. `lib/features/home/screens/new_home_screen.dart`

**Add popup trigger based on navigation extra:**

```dart
class NewHomeScreen extends StatefulWidget {
  final bool showCreateAgentPopup;  // Add parameter
  
  const NewHomeScreen({super.key, this.showCreateAgentPopup = false});

  @override
  State<NewHomeScreen> createState() => _NewHomeScreenState();
}

class _NewHomeScreenState extends State<NewHomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    // Show popup after first frame if flag is true
    if (widget.showCreateAgentPopup) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CreateAgentPopup.show(context);
      });
    }
  }
  
  // ... rest of build method
}
```

**Update home route to pass extra:**

```dart
// In home_route.dart
@override
Page<dynamic> pageBuilder(BuildContext context, GoRouterState state) {
  final extra = state.extra as Map<String, dynamic>?;
  final showPopup = extra?['showCreateAgentPopup'] ?? false;
  
  return buildPageWithAnimation(
    context: context,
    state: state,
    child: NewHomeScreen(showCreateAgentPopup: showPopup),
  );
}
```

---

## Expected Behavior

1. **Onboarding Flow**:
   - Screen 1: "Discover Your Personal AI Agents" with description about creating intelligent agents
   - Screen 2: "Learn & Grow with AI" with description about personalized feeds

2. **Sign-in Screen**:
   - "Sign in Later" button at top-right (replaces "Skip")
   - Same anonymous sign-in functionality
   - After any successful auth → navigate to Follow Agents screen

3. **Follow Agents Screen**:
   - Header with title "Follow Your Agents"
   - Subtitle explaining minimum 5 selection
   - Progress indicator showing "X/5 selected"
   - List of all recommended agents with selection checkmark
   - Next button only appears when >= 5 agents selected
   - Next button creates all selected agents and navigates to home

4. **Home Screen Popup**:
   - Shows immediately after arriving from Follow Agents screen
   - Title: "While your agents are loading..."
   - Subtitle: "Create your first custom agent"
   - "Create Agent" button → navigates to agent creation flow
   - "Maybe Later" button → dismisses popup

---

## Edge Cases

- User tries to go back from Follow Agents screen → Should not be allowed (or confirm exit)
- User selects/deselects agents rapidly → State should handle correctly
- User has already followed recommended agents in previous session → Follow Agents screen should still show (first-time flow)
- Network error during agent creation → Should handle gracefully and still navigate
- Popup dismissed → Should not show again on this session

---

## Dependencies

- `flutter_bloc` for state management
- Existing `AgentBloc` for creating agents
- Existing `RecommendedAgentData` for agent templates
- `go_router` for navigation
