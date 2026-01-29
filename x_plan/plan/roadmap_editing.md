# Roadmap Section Editing with AI

## Overview
Implement a new AI function call `edit_roadmap_section` that enables editing a specific section of the roadmap rather than regenerating the entire roadmap. When a user types in the roadmap input, the current section index is sent along with the message so the AI can return targeted edits for just that section.

## Key Optimization
Instead of `update_roadmap` returning all sections (potentially 100+ units), `edit_roadmap_section` will only return:
- The `sectionIndex` to identify which section to update
- The updated section data (title, description, topics)

This dramatically reduces token usage and response time.

## Files to Create/Modify

### 1. Create `lib/shared/ai/functions/edit_roadmap_section_function.dart`

```dart
// New function for editing a single section of the roadmap
// Takes sectionIndex and section data, updates only that section in draft

class EditRoadmapSectionFunction extends BaseFunctionCall {
  EditRoadmapSectionFunction() : super('edit_roadmap_section');

  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      name,
      'Edit a specific section of the roadmap by index. Use this instead of update_roadmap when user wants to modify a particular section.',
      parameters: {
        'sectionIndex': Schema.integer(description: 'Zero-based index of the section to edit'),
        'section': Schema.object(
          description: 'The updated section data',
          properties: {
            'title': Schema.string(description: 'Section title'),
            'description': Schema.string(description: 'Section description'),
            'topics': Schema.array(
              description: 'Topics within this section',
              items: Schema.object(
                properties: {
                  'title': Schema.string(...),
                  'description': Schema.string(...),
                },
              ),
            ),
          },
        ),
      },
    );
  }

  @override
  Future<Map<String, dynamic>> handleCall(Map<String, dynamic> args) async {
    // 1. Get sectionIndex from args
    // 2. Get section data from args
    // 3. Update only that section in DraftPlanService
    // 4. Return success with section info
  }
}
```

### 2. Modify `lib/shared/ai/services/plan_chat_service.dart`

```dart
// Add import for new function
import 'package:practae/shared/ai/functions/edit_roadmap_section_function.dart';

// Add to functionDeclarations list:
List<BaseFunctionCall> get functionDeclarations => [
  // ... existing functions
  EditRoadmapSectionFunction(),  // NEW
  // ...
];
```

### 3. Modify `lib/features/chat/logic/roadmap_cubit.dart`

```dart
// Add method to update a single section by index
void updateSection(int index, SectionRoadmapModel section) {
  if (index < 0 || index >= state.sections.length) return;
  
  final updatedSections = List<SectionRoadmapModel>.from(state.sections);
  updatedSections[index] = section;
  emit(state.copyWith(sections: updatedSections));
}
```

### 4. Modify `lib/features/chat/screens/roadmap_screen.dart`

```dart
// Update _handleChatInput to send current section context
void _handleChatInput() {
  final text = _inputController.text.trim();
  if (text.isEmpty) return;
  
  final currentIndex = context.read<RoadmapCubit>().state.currentSectionIndex;
  final section = context.read<RoadmapCubit>().state.sections[currentIndex];
  
  // Format: include section context for AI
  final contextMessage = '[EDITING_SECTION:$currentIndex|${section.title}] $text';
  
  // Send to PlanChatCubit
  context.read<PlanChatCubit>().sendRoadmapEditRequest(contextMessage, currentIndex);
  _inputController.clear();
}
```

### 5. Modify `lib/features/chat/logic/plan_chat_cubit.dart`

```dart
// Add method for roadmap edit requests with section context
void sendRoadmapEditRequest(String text, int sectionIndex) {
  if (text.trim().isEmpty) return;

  final uuid = const Uuid();
  final message = ChatMessageModel(id: uuid.v4(), text: text, isUser: true);
  _addMessage(message);
  
  // Send with section context embedded for AI
  _service.sendMessage(text);
}

// In _handleFunctionCall, add case for edit_roadmap_section:
case 'edit_roadmap_section':
  final index = args['sectionIndex'] as int?;
  if (index != null) {
    _log.debug('_handleFunctionCall', 'Section $index edited');
    emit(state.copyWith(roadmapSectionUpdated: index));
  }
  break;
```

### 6. Modify `lib/features/plan/services/draft_plan_service.dart`

```dart
// Add method to update a single section by index
void updateRoadmapSection(int index, SectionRoadmapModel section) {
  if (_draft == null) return;
  if (index < 0 || index >= _draft!.roadmap.length) return;
  
  final updatedRoadmap = List<SectionRoadmapModel>.from(_draft!.roadmap);
  updatedRoadmap[index] = section;
  _draft = _draft!.copyWith(roadmap: updatedRoadmap);
}
```

### 7. Update `assets/prompts/plan_chat_system.txt`

Add to FUNCTIONS section:
```
edit_roadmap_section(sectionIndex, section) - Edit a specific section (more efficient than update_roadmap for single section edits)
```

Add ROADMAP EDITING OPTIMIZATION section:
```
ROADMAP EDITING OPTIMIZATION:
• When message contains [EDITING_SECTION:X|Title], user is viewing section X
• For single section edits: Use edit_roadmap_section (returns only changed section)
• For multi-section changes: Use update_roadmap (returns all sections)
• PREFER edit_roadmap_section for efficiency when user is editing current section

Examples:
- User at section 2: "Add more topics here" → edit_roadmap_section(sectionIndex: 2, section: {...})
- User: "Reorganize all sections" → update_roadmap (full roadmap needed)
```

## Expected Behavior

1. User is on section 3 (index 2) viewing "Data Structures"
2. User types: "Add a topic about linked lists"
3. System sends: `[EDITING_SECTION:2|Data Structures] Add a topic about linked lists`
4. AI returns: `edit_roadmap_section(sectionIndex: 2, section: {title: "Data Structures", topics: [...existing + linked lists]})`
5. Only section 2 is updated in draft, UI refreshes that section

## Edge Cases

1. **Section index out of bounds**: Return error, don't crash
2. **User requests multi-section edit**: AI should fallback to `update_roadmap`
3. **Empty topics array**: Preserve existing topics if not specified
4. **Section deleted during edit**: Handle gracefully with error response

## Token Optimization Comparison

| Scenario | update_roadmap | edit_roadmap_section |
|----------|---------------|---------------------|
| 100 units, edit 1 section | ~3000 tokens | ~300 tokens |
| 10 sections, add 1 topic | Full roadmap returned | 1 section returned |

## Implementation Order

1. Create `EditRoadmapSectionFunction` 
2. Add to `PlanChatService`
3. Update `DraftPlanService` with `updateRoadmapSection`
4. Update `RoadmapCubit` state handling
5. Update `RoadmapScreen` to send section context
6. Update `PlanChatCubit` to handle new function
7. Update system prompt
8. Test and verify

## Dependencies

- `RoadmapScreen` → `RoadmapCubit` (for current section index)
- `RoadmapScreen` → `PlanChatCubit` (for sending edit requests)
- `EditRoadmapSectionFunction` → `DraftPlanService` (for updating section)
