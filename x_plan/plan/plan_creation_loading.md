# Plan Creation Loading Screen Feature

## Overview

When the user creates a plan (via `create_learn_plan` function), instead of showing a SnackBar and immediately popping back, we should:
1. Navigate to a loading screen with animation
2. Show progress/status while plan is being created and first practae is generated
3. Once complete, navigate back to the home screen

## Current Flow

1. User completes chat conversation with AI
2. AI calls `create_learn_plan` function
3. `CreatePlanFunction` saves the plan and generates first practae
4. `PlanChatCubit` emits `createdPlanId`
5. `ChatScreen` listens for `createdPlanId` changes
6. Shows SnackBar and pops back via `Navigator.of(context).pop()`

## New Flow

1. User completes chat conversation with AI
2. AI calls `create_learn_plan` function
3. `PlanChatCubit` emits `isCreatingPlan: true` state BEFORE calling CreatePlanFunction
4. `ChatScreen` listens for `isCreatingPlan` change and navigates to `PlanCreationLoadingScreen`
5. `CreatePlanFunction` saves the plan and generates first practae
6. On completion, `PlanChatCubit` emits `createdPlanId` and `isCreatingPlan: false`
7. `PlanCreationLoadingScreen` listens for completion and navigates to home

## AI-DESC Comments Found

None found in relevant files.

## Files to Create/Modify

### 1. CREATE: `lib/features/chat/screens/plan_creation_loading_screen.dart`

New loading screen with animation and progress indicator.

### 2. MODIFY: `lib/features/chat/logic/plan_chat_state.dart`

Add `isCreatingPlan` field to state.

### 3. MODIFY: `lib/features/chat/logic/plan_chat_cubit.dart`

Emit `isCreatingPlan: true` before plan creation starts.

### 4. MODIFY: `lib/features/chat/screens/chat_screen.dart`

Listen for `isCreatingPlan` and navigate to loading screen.

---

## Pseudo Code

### 1. `lib/features/chat/screens/plan_creation_loading_screen.dart` (CREATE)

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:practae/features/chat/logic/plan_chat_cubit.dart';
import 'package:practae/routing/routes/route.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';

class PlanCreationLoadingScreen extends StatelessWidget {
  const PlanCreationLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<PlanChatCubit, PlanChatState>(
      listenWhen: (previous, current) => 
        previous.createdPlanId != current.createdPlanId,
      listener: (context, state) {
        if (state.createdPlanId != null) {
          // Navigate to home and clear navigation stack
          context.go(AppRoute.home.route());
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Loading animation
                const _LoadingAnimation(),
                const SizedBox(height: 32),
                // Title
                Text(
                  'Creating your plan...',
                  style: AppFonts.heading3(),
                ),
                const SizedBox(height: 12),
                // Subtitle
                Text(
                  'Setting up your personalized learning journey',
                  style: AppFonts.bodySmall(color: AppColors.darkGray7),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingAnimation extends StatefulWidget {
  const _LoadingAnimation();

  @override
  State<_LoadingAnimation> createState() => _LoadingAnimationState();
}

class _LoadingAnimationState extends State<_LoadingAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.coral.withOpacity(0.1),
          ),
          child: Center(
            child: SizedBox(
              width: 48,
              height: 48,
              child: CircularProgressIndicator(
                color: AppColors.coral,
                strokeWidth: 3,
              ),
            ),
          ),
        );
      },
    );
  }
}
```

### 2. `lib/features/chat/logic/plan_chat_state.dart` (MODIFY)

Add `isCreatingPlan` field:

```dart
// In PlanChatState class, add field:
final bool isCreatingPlan;

// In constructor, add default:
this.isCreatingPlan = false,

// In copyWith method, add:
bool? isCreatingPlan,

// In copyWith return, add:
isCreatingPlan: isCreatingPlan ?? this.isCreatingPlan,

// In props list, add:
isCreatingPlan,
```

### 3. `lib/features/chat/logic/plan_chat_cubit.dart` (MODIFY)

Emit `isCreatingPlan: true` when plan creation starts:

```dart
// In _handleFunctionCall method, update create_learn_plan case:
case 'create_learn_plan':
  // Emit creating state FIRST
  emit(state.copyWith(isCreatingPlan: true));
  
  final planId = args['planId'] as String?;
  if (planId != null) {
    emit(state.copyWith(
      createdPlanId: planId,
      isCreatingPlan: false,
    ));
    // ... rest of existing code
  }
  break;
```

### 4. `lib/features/chat/screens/chat_screen.dart` (MODIFY)

Update BlocListener to navigate to loading screen:

```dart
// Update the BlocListener to listen for isCreatingPlan as well:
return BlocListener<PlanChatCubit, PlanChatState>(
  listenWhen: (previous, current) => 
    previous.isCreatingPlan != current.isCreatingPlan ||
    previous.createdPlanId != current.createdPlanId,
  listener: (context, state) {
    if (state.isCreatingPlan && state.createdPlanId == null) {
      // Navigate to loading screen
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: context.read<PlanChatCubit>(),
            child: const PlanCreationLoadingScreen(),
          ),
        ),
      );
    }
    // Remove the old createdPlanId navigation - handled by loading screen now
  },
  child: Scaffold(...),
);
```

---

## Expected Behavior

1. User goes through chat to create a plan
2. AI calls `create_learn_plan` function
3. Screen transitions to loading screen with "Creating your plan..." message
4. Plan is saved and first practae is generated in background
5. Once complete, automatically navigates to home screen
6. Home screen shows the new plan in the list

## Edge Cases

- **Error during creation**: Should show error message and allow retry or go back
- **User presses back on loading screen**: Should be disabled (WillPopScope)
- **App backgrounded during loading**: Should continue and complete when resumed
