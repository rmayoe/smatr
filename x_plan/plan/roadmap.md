# Roadmap Feature Implementation Plan

## Overview

This feature implements a dedicated **Roadmap UI** that users can view and edit during the learn plan creation process. When the user requests a roadmap during plan creation, they'll see an expandable/minimized preview card. When expanded (maximized), it navigates to a full-page **RoadmapScreen** (similar to `demo_roadmap.dart`) where users can:

- View sections and units under each section (paginated by section)
- Edit the roadmap via chat input (add/remove units, add/remove sections)
- Ensure the roadmap contains **at least 100 units** spanning a **100-day timespan** (concepts explained in-depth)

---

## Key Requirements

1. **100-Day Default Span**: Roadmap must contain at least 100 units (1 unit per day)
2. **In-depth Concepts**: Topics should be granular and detailed to fill 100 days
3. **Chat-based Editing**: Users can type in the input box to modify sections/units
4. **Similar UI to Personalization Flow**: Expandable card → Full-page when maximized
5. **PageView Navigation**: Swipe through sections, each page shows section number, title, and units

---

## Files to Create/Modify

### 1. NEW: `lib/features/chat/screens/roadmap_screen.dart`
Full-page roadmap editor with PageView for sections.

### 2. NEW: `lib/features/chat/widgets/roadmap_preview_card.dart`
Minimized preview card shown in chat (tappable to expand).

### 3. NEW: `lib/features/chat/logic/roadmap_cubit.dart`
State management for roadmap editing.

### 4. NEW: `lib/features/chat/logic/roadmap_state.dart`
State class for roadmap cubit.

### 5. MODIFY: `lib/shared/ai/enums/ui_function_type.dart`
Add new UI function type for showing roadmap editor.

### 6. NEW: `lib/shared/ai/functions/show_roadmap_ui_function.dart`
New AI function to trigger roadmap editor UI.

### 7. MODIFY: `lib/shared/ai/services/plan_chat_service.dart`
Register the new roadmap UI function.

### 8. MODIFY: `lib/features/chat/logic/plan_chat_cubit.dart`
Handle the new `showRoadmapUI` function type.

### 9. MODIFY: `lib/features/chat/screens/chat_screen.dart`
Show the roadmap preview card when active.

### 10. MODIFY: `assets/prompts/plan_chat_system.txt`
Update prompt for 100-day minimum, in-depth topics, and roadmap editing capabilities.

---

## Pseudo Code

### 1. `lib/shared/ai/enums/ui_function_type.dart`

```dart
enum UIFunctionType {
  showFrequencyUI('show_frequency_ui'),
  showRoadmapPromptUI('show_roadmap_prompt_ui'),
  showPersonalizeUI('show_personalize_ui'),
  previewPlan('preview_plan'),
  showRoadmapUI('show_roadmap_ui'); // NEW: Show editable roadmap UI

  // ... rest unchanged
}
```

### 2. `lib/shared/ai/functions/show_roadmap_ui_function.dart`

```dart
import 'package:firebase_ai/firebase_ai.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/enums/ui_function_type.dart';

/// Triggers the roadmap editor UI for user to view and edit the roadmap.
/// This is a UI function - triggers client-side UI (isClientSide: true).
class ShowRoadmapUIFunction extends BaseFunctionCall {
  ShowRoadmapUIFunction()
    : super(UIFunctionType.showRoadmapUI.functionName, isClientSide: true);

  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      name,
      'Show the roadmap editor UI where users can view and edit sections and units',
      parameters: {
        'prompt': Schema.string(
          description: 'Optional prompt message to show with the roadmap',
          nullable: true,
        ),
      },
    );
  }

  @override
  Future<Map<String, dynamic>> handleCall(Map<String, dynamic> args) async {
    return {'action': 'show_roadmap_ui', 'prompt': args['prompt']};
  }
}
```

### 3. `lib/shared/ai/services/plan_chat_service.dart` (MODIFY)

```dart
// Add to imports
import 'package:practae/shared/ai/functions/show_roadmap_ui_function.dart';

// Add to functionDeclarations list
ShowRoadmapUIFunction(),
```

### 4. `lib/features/chat/logic/roadmap_state.dart`

```dart
part of 'roadmap_cubit.dart';

class RoadmapState with EquatableMixin {
  final List<SectionRoadmapModel> sections;
  final int currentSectionIndex;
  final CubitStatus status;
  final String? errorMessage;

  const RoadmapState({
    this.sections = const [],
    this.currentSectionIndex = 0,
    this.status = CubitStatus.initial,
    this.errorMessage,
  });

  int get totalUnits => sections.fold(0, (sum, s) => sum + s.roadmaps.length);

  RoadmapState copyWith({...}) { ... }

  @override
  List<Object?> get props => [sections, currentSectionIndex, status, errorMessage];
}
```

### 5. `lib/features/chat/logic/roadmap_cubit.dart`

```dart
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/di.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/features/plan/services/draft_plan_service.dart';
import 'package:practae/shared/domain/models/section_roadmap_model.dart';

part 'roadmap_state.dart';

/// Cubit for managing roadmap viewing state.
/// Note: AI handles all roadmap modifications via chat - this cubit is read-only for display.
class RoadmapCubit extends Cubit<RoadmapState> {
  RoadmapCubit() : super(const RoadmapState());

  final _draftService = gi<DraftPlanService>();

  /// Load sections from draft plan
  void loadFromDraft() {
    final draft = _draftService.draft;
    if (draft != null) {
      emit(state.copyWith(sections: draft.roadmap, status: CubitStatus.success));
    }
  }

  /// Refresh sections from draft (called after AI updates roadmap)
  void refreshFromDraft() {
    loadFromDraft();
  }

  /// Update current page/section index for PageView navigation
  void setCurrentSection(int index) {
    emit(state.copyWith(currentSectionIndex: index));
  }
}
```

### 6. `lib/features/chat/widgets/roadmap_preview_card.dart`

```dart
import 'package:flutter/material.dart';
import 'package:practae/di.dart';
import 'package:practae/features/plan/services/draft_plan_service.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/constants.dart';

class RoadmapPreviewCard extends StatelessWidget {
  const RoadmapPreviewCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final draft = gi<DraftPlanService>().draft;
    if (draft == null || draft.roadmap.isEmpty) return const SizedBox.shrink();

    final totalUnits = draft.roadmap.fold(0, (sum, s) => sum + s.roadmaps.length);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.lightGrey9,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: black015),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Roadmap icon
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.coral.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.route_outlined, color: AppColors.coral, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Learning Roadmap',
                        style: AppFonts.bodyMedium(color: AppColors.text, fontWeight: semiBold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${draft.roadmap.length} sections • $totalUnits units',
                        style: AppFonts.caption(color: AppColors.text03),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: AppColors.text03),
              ],
            ),
            const SizedBox(height: 12),
            // Mini preview of first 2-3 sections
            ...draft.roadmap.take(3).map((section) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.text03,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      section.title,
                      style: AppFonts.bodySmall(color: AppColors.text02),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '${section.roadmaps.length} units',
                    style: AppFonts.caption(color: AppColors.text04),
                  ),
                ],
              ),
            )),
            if (draft.roadmap.length > 3)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '+${draft.roadmap.length - 3} more sections',
                  style: AppFonts.caption(color: AppColors.text04),
                ),
              ),
            const SizedBox(height: 12),
            // Tap to expand hint
            Center(
              child: Text(
                'Tap to view & edit',
                style: AppFonts.caption(color: AppColors.coral, fontWeight: medium),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

### 7. `lib/features/chat/screens/roadmap_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/features/chat/logic/roadmap_cubit.dart';
import 'package:practae/shared/domain/models/section_roadmap_model.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/constants.dart';

class RoadmapScreen extends StatefulWidget {
  const RoadmapScreen({super.key});

  @override
  State<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends State<RoadmapScreen> {
  final TextEditingController _inputController = TextEditingController();
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    context.read<RoadmapCubit>().loadFromDraft();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _handleChatInput() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    // TODO: Send to AI for processing edits
    // For now, clear input
    _inputController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RoadmapCubit, RoadmapState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Column(
              children: [
                // Header with back button, progress, step counter
                _RoadmapHeader(
                  currentStep: state.currentSectionIndex + 1,
                  totalSteps: state.sections.length,
                  onBack: () => Navigator.of(context).pop(),
                ),

                // PageView for sections
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: state.sections.length,
                    onPageChanged: (index) {
                      context.read<RoadmapCubit>().setCurrentSection(index);
                    },
                    itemBuilder: (context, index) {
                      final section = state.sections[index];
                      return _RoadmapPage(
                        section: section,
                        sectionNumber: index + 1,
                        totalSections: state.sections.length,
                      );
                    },
                  ),
                ),

                // Page indicators
                _PageIndicators(
                  currentPage: state.currentSectionIndex,
                  totalPages: state.sections.length,
                ),

                // Chat input for editing
                _RoadmapInput(
                  controller: _inputController,
                  onSend: _handleChatInput,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RoadmapHeader extends StatelessWidget {
  const _RoadmapHeader({
    required this.currentStep,
    required this.totalSteps,
    required this.onBack,
  });

  final int currentStep;
  final int totalSteps;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          _BackButton(onTap: onBack),
          const SizedBox(width: 16),
          const Spacer(),
          SizedBox(
            width: 100,
            child: _ProgressBar(progress: totalSteps > 0 ? currentStep / totalSteps : 0),
          ),
          const Spacer(),
          const SizedBox(width: 16),
          Text('$currentStep/$totalSteps', style: AppFonts.bodySmall(color: AppColors.text01)),
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: const Color(0xFFF7F7F7),
          shape: BoxShape.circle,
          border: Border.all(color: black015),
        ),
        child: Icon(Icons.arrow_back_ios_new, size: 13, color: AppColors.text04),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 6,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(3),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade400,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }
}

class _RoadmapPage extends StatelessWidget {
  const _RoadmapPage({
    required this.section,
    required this.sectionNumber,
    required this.totalSections,
  });

  final SectionRoadmapModel section;
  final int sectionNumber;
  final int totalSections;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 24),
          Text(
            section.title,
            style: AppFonts.titleMedium(color: AppColors.text, fontWeight: semiBold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 60),
          _SectionNumberCard(number: sectionNumber, totalSections: totalSections),
          const SizedBox(height: 40),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: _UnitsCard(units: section.roadmaps),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SectionNumberCard extends StatelessWidget {
  const _SectionNumberCard({required this.number, required this.totalSections});
  final int number;
  final int totalSections;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Left line
        Container(
          width: 60,
          height: 4,
          decoration: BoxDecoration(
            color: number > 1 ? Colors.grey.shade300 : Colors.transparent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        // Number card
        Container(
          width: 80,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade400, width: 2),
          ),
          alignment: Alignment.center,
          child: Text(
            '$number',
            style: AppFonts.titleLarge(color: AppColors.text, fontWeight: semiBold),
          ),
        ),
        // Right line
        Container(
          width: 60,
          height: 4,
          decoration: BoxDecoration(
            color: number < totalSections ? Colors.grey.shade300 : Colors.transparent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }
}

class _UnitsCard extends StatelessWidget {
  const _UnitsCard({required this.units});
  final List<RoadmapModel> units;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Units',
            style: AppFonts.bodyMedium(color: AppColors.text, fontWeight: semiBold),
          ),
          const SizedBox(height: 16),
          ...units.map(
            (unit) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('•  ', style: AppFonts.bodyMedium(color: AppColors.text03)),
                  Expanded(
                    child: Text(
                      unit.title,
                      style: AppFonts.bodyMedium(color: AppColors.text03, fontWeight: medium),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PageIndicators extends StatelessWidget {
  const _PageIndicators({required this.currentPage, required this.totalPages});
  final int currentPage;
  final int totalPages;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(totalPages, (index) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: currentPage == index ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: currentPage == index ? Colors.grey.shade600 : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(4),
            ),
          );
        }),
      ),
    );
  }
}

class _RoadmapInput extends StatelessWidget {
  const _RoadmapInput({required this.controller, required this.onSend});
  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(32),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: 'Type to edit sections...',
                  hintStyle: AppFonts.bodySmall(color: AppColors.text02),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.all(8),
                ),
                style: AppFonts.bodySmall(color: AppColors.text),
                onSubmitted: (_) => onSend(),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onSend,
              child: Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_upward, size: 16, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

### 8. `lib/features/chat/logic/plan_chat_cubit.dart` (MODIFY)

Add case for `showRoadmapUI`:

```dart
// In _handleFunctionCall method, add:
case UIFunctionType.showRoadmapUI:
  emit(state.copyWith(activeUIFunction: UIFunctionType.showRoadmapUI));
  final prompt = args['prompt'] as String? ?? 'Here\'s your learning roadmap. You can edit it below.';
  final message = ChatMessageModel(
    id: uuid.v4(),
    text: prompt,
    isUser: false,
    showRoadmapPreview: true, // NEW field
  );
  _addMessage(message);
  break;
```

### 9. `lib/features/chat/models/chat_message_model.dart` (MODIFY)

Add `showRoadmapPreview` field:

```dart
class ChatMessageModel {
  // ... existing fields
  final bool showRoadmapPreview; // NEW

  const ChatMessageModel({
    // ... existing params
    this.showRoadmapPreview = false,
  });
}
```

### 10. `lib/features/chat/screens/chat_screen.dart` (MODIFY)

Show `RoadmapPreviewCard` when `showRoadmapPreview` is true:

```dart
// In message list builder, after the message bubble:
if (message.showRoadmapPreview) ...[
  const SizedBox(height: 8),
  RoadmapPreviewCard(
    onTap: () => Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => RoadmapCubit(),
          child: const RoadmapScreen(),
        ),
      ),
    ),
  ),
],
```

### 11. `assets/prompts/plan_chat_system.txt` (MODIFY)

Update prompt to reflect 100-day/100-unit requirement:

```txt
ROADMAP REQUIREMENTS:
• Default plan duration: 100 days (minimum 100 units across all sections)
• Sections: Create 5-8 well-structured sections
• Units per section: Average 15-20 units per section (more granular topics)
• In-depth topics: Break down concepts into smaller, digestible daily lessons
• Each unit = 1 day of learning content

ROADMAP GENERATION GUIDELINES:
• After update_roadmap, call show_roadmap_ui to let user view/edit
• User can type edits like: "Add a section about X", "Remove unit Y", "Add more units to section Z"
• If user requests roadmap edits via chat, update_roadmap again, then show_roadmap_ui

ROADMAP EDITING EXAMPLES:
- User: "Add more units about data structures"
  → update_roadmap with expanded data structures section
  → show_roadmap_ui

- User: "Remove the advanced algorithms section"
  → update_roadmap without that section
  → show_roadmap_ui

- User: "This looks good"
  → proceed to preview_plan
```

---

## Data Flow

```
┌─────────────────┐     ┌──────────────────┐     ┌─────────────────┐
│                 │     │                  │     │                 │
│  AI generates   │────▶│  update_roadmap  │────▶│  DraftPlanService│
│  100+ units     │     │  function called │     │  stores roadmap │
│                 │     │                  │     │                 │
└─────────────────┘     └──────────────────┘     └─────────────────┘
         │                                                │
         │                                                │
         ▼                                                ▼
┌─────────────────┐                             ┌─────────────────┐
│                 │                             │                 │
│  show_roadmap_ui│────────────────────────────▶│  Chat shows     │
│  function called│                             │  RoadmapPreview │
│                 │                             │                 │
└─────────────────┘                             └─────────────────┘
                                                          │
                                                          │ User taps
                                                          ▼
                                                ┌─────────────────┐
                                                │                 │
                                                │  RoadmapScreen  │
                                                │  (full page)    │
                                                │                 │
                                                └─────────────────┘
                                                          │
                                                          │ User types edit
                                                          ▼
                                                ┌─────────────────┐
                                                │                 │
                                                │  Send to AI     │
                                                │  for processing │
                                                │                 │
                                                └─────────────────┘
```

---

## Expected Behavior

1. **During Plan Creation**:
   - User selects "Yes, create a roadmap"
   - AI generates a comprehensive roadmap with 100+ units (5-8 sections)
   - `update_roadmap` is called to save to draft
   - `show_roadmap_ui` is called to show the preview card

2. **Viewing Roadmap**:
   - Chat displays `RoadmapPreviewCard` with section count and unit count
   - User taps card → navigates to `RoadmapScreen`
   - PageView shows one section at a time (swipe to navigate)
   - Each page shows: section title, section number, units list

3. **Editing Roadmap**:
   - User types in the input box on `RoadmapScreen`
   - Message is sent to AI for interpretation
   - AI calls `update_roadmap` with modified sections
   - UI updates to reflect changes

4. **Validation**:
   - Before creating plan, check that total units >= 100
   - If not, AI should add more granular topics

---

## Edge Cases

1. **Less than 100 units**: AI should be prompted to add more detailed topics
2. **Empty sections**: Validate each section has at least 1 unit
3. **User deletes too many**: Warn if units drop below 100
4. **Navigation**: Back button returns to chat, preserving edits in draft

---

## Implementation Order

1. Add `showRoadmapUI` to `UIFunctionType` enum
2. Create `ShowRoadmapUIFunction`
3. Register function in `PlanChatService`
4. Create `RoadmapState` and `RoadmapCubit`
5. Create `RoadmapPreviewCard` widget
6. Create `RoadmapScreen`
7. Update `ChatMessageModel` with `showRoadmapPreview` field
8. Handle new function type in `PlanChatCubit`
9. Update `chat_screen.dart` to show preview card
10. Update `plan_chat_system.txt` prompt

---

## Notes

- The roadmap editing via chat will send messages to the AI, which will interpret and call `update_roadmap` accordingly
- For MVP, basic editing (add/remove sections/units) via direct cubit calls can be implemented
- Advanced AI-powered editing (natural language) requires the AI service integration
