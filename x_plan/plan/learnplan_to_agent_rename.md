# Refined Plan: LearnPlan to Agent Rename Refactor

## User Instructions
Refactor the codebase to rename "learn plan" concept to "agent" throughout the app. This includes updating terminology from "LearnPlan" → "Agent" and "plan" → "agent" where it refers to this feature, plus a structural change: replacing the `roadmap` with a simpler `preferredContent` list.

## Context
- Core model: `LearnPlanModel` in [lib/shared/domain/models/learn_plan_model.dart](lib/shared/domain/models/learn_plan_model.dart)
- Repository: `LearnPlanRepository` in [lib/shared/data/repositories/learn_plan_repository.dart](lib/shared/data/repositories/learn_plan_repository.dart)
- Bloc: `LearnPlanBloc` in [lib/features/plan/blocs/learn_plan_bloc.dart](lib/features/plan/blocs/learn_plan_bloc.dart)
- Local entity: `LearnPlanLocalEntity` in [lib/shared/domain/entities/local/learn_plan_local_entity.dart](lib/shared/domain/entities/local/learn_plan_local_entity.dart)
- UI already has `AgentsScreen` showing "Plans" text - needs update
- Datastore enum `DatastoreDataString.learnPlan` in [lib/shared/data/datasource/hive/datastore.dart](lib/shared/data/datasource/hive/datastore.dart)
- AI function `create_learn_plan` in prompts and code

## Plan

### File Renames (7 files)
Rename the following files from `learn_plan_*` to `agent_*`:
- `learn_plan_model.dart` → `agent_model.dart`
- `learn_plan_repository.dart` → `agent_repository.dart`
- `learn_plan_bloc.dart` → `agent_bloc.dart`
- `learn_plan_state.dart` → `agent_state.dart`
- `learn_plan_local_entity.dart` → `agent_local_entity.dart`
- `learn_plan_local_entity.g.dart` → `agent_local_entity.g.dart`
- `learn_plan_fixtures.dart` → `agent_fixtures.dart`

### Class/Type Renames
- `LearnPlanModel` → `AgentModel`
- `LearnPlanRepository` → `AgentRepository`
- `ILearnPlanRepository` → `IAgentRepository`
- `LearnPlanBloc` → `AgentBloc`
- `LearnPlanState` → `AgentState`
- `LearnPlanLocalEntity` → `AgentLocalEntity`
- `LearnPlanLocalEntityAdapter` → `AgentLocalEntityAdapter`

### Property/Field Renames
- `learnPlanId` → `agentId` (in `PractaeLocalEntity`, `PractaeModel`, prompts)
- `DatastoreDataString.learnPlan` → `DatastoreDataString.agent`

### Model Structure Change
Replace the complex roadmap structure with a simpler preferred content list in `AgentModel`:
- Remove: `List<SectionRoadmapModel> roadmap`
- Remove: `List<String> completedRoadmapIds`
- Remove: `List<ChatHistoryModel> chats`
- Remove: `DisplayTimeModel displayTime`
- Add: `List<String> preferredContent` — list of interested subtopics/content areas
- Keep: `List<PersonalizeDataModel>? personalization` — dynamic Q&A pairs from onboarding

### Agent Creation Flow (Updated)
1. User taps create → Enter agent **name**
2. **Personalization screens** (progressive, ~60 seconds):
   - Topic selection (multi-select): What do you want to learn?
   - Current level: Beginner, Intermediate, Advanced
   - Learning goal: Basics, Work/school, Exam, Build, Curious
   - Post length: 30s, 1min, 3min, 5min
   - Learning style: Simple explanations, Examples first, Step-by-step, Analogies, Challenges
3. Agent created with personalization data stored as `List<PersonalizeDataModel>`
4. Additional preferences (tone, format, etc.) can be added later

### Personalization Questions Guide
Questions stored dynamically in `PersonalizeDataModel` (question + answer pairs):

**Core Learning Intent (must have):**
- Topic: What do you want to learn? (Programming, Design, History, Business, Language, Personal growth, Other)
- Level: What's your current level? (Beginner, Intermediate, Advanced)
- Goal: What's your goal? (Basics, Work/school, Exam, Build, Curious)

**Learning Style & Format:**
- Post length: How short should daily posts be? (30s, 1min, 3min, 5min)
- Style: How do you prefer to learn? (Simple explanations, Examples first, Step-by-step, Analogies, Challenges)
- Format: What format do you enjoy? (Text, Carousels, Q&A, Quizzes, Challenges)

**Tone & Personality:**
- Tone: What tone should your AI use? (Friendly, Professional, Motivational, Direct, Socratic)
- Encouragement: Do you want encouragement or just facts? (Encourage me, Just teach, Mix both)

**Knowledge Calibration:**
- Prior knowledge: What should the AI assume you already know?
- Struggle area: What do you struggle with most? (Concepts, Practice, Remembering, Applying)

This also affects:
- `AgentLocalEntity`: Update fields to match new model structure
- Remove `SectionRoadmapModel`, `ChatHistoryModel`, `DisplayTimeModel` dependencies from agent model
- AI functions: Remove roadmap-related functions (`update_roadmap`, `edit_roadmap_section`, `show_roadmap_ui`, `show_roadmap_prompt_ui`)
- Prompts: Update to use `preferredContent` and `personalization` for content generation

### Folder Rename
- `lib/features/plan/` → `lib/features/agent/` (contains blocs, screens, services)

### UI Text Updates
- `AgentsScreen`: Redesign top section:
  - Title: "Smart Agents" with search icon on the right
  - Filter tabs below title: "Active" / "Retired" (pill-shaped toggle buttons)
  - List agents filtered by active/retired status
- `AgentsScreen`: Replace FAB with full-width "+ New Agent" button above the bottom navigation bar (pill-shaped, light gray background)
- `FeedsScreen`: Remove create button/FAB — agent creation only available from Agents tab
- `AgentCard`: Use the card design from `demo_agents.dart` `_AgentCard` widget:
  - Left: 40x40 rounded avatar placeholder
  - Right content:
    - Row: User icon + agent name (bold)
    - Row: Info icon + description text (gray, multiline)
    - Row: Stats — edit icon + "X posts" | stats icon + "X% impression"
  - White background, rounded corners (18), light gray border
- `PlanSection` → `AgentSection`: Update empty state text "No plans yet" → "No agents yet"
- `plan_section.dart` → `agent_section.dart`
- `PlanDetailScreen` → `AgentDetailScreen`
- Route: `AppRoute.planDetail` → `AppRoute.agentDetail`

### Agent Model Updates
Add `isRetired` field to `AgentModel`:
- `bool isRetired` — defaults to `false`, allows filtering between Active and Retired agents

### AI/Prompt Updates
- `plan_chat_system.txt`: Replace with simpler agent creation flow (no chat-based roadmap building)
- `practae_content_system.txt`: Update to use `preferredContent` and `personalization` for content generation — include level, goal, style, tone preferences
- `create_plan_function.dart` → `create_agent_function.dart`
- `preview_plan_function.dart` → `preview_agent_function.dart`
- Update function name string from `'create_learn_plan'` to `'create_agent'`
- Remove roadmap functions: `update_roadmap_function.dart`, `edit_roadmap_section_function.dart`, `show_roadmap_ui_function.dart`, `show_roadmap_prompt_ui_function.dart`

### New UI Screens for Onboarding
Create personalization screens in `lib/features/agent/screens/onboarding/`:
- `agent_name_screen.dart` — Text input for agent name
- `topic_selection_screen.dart` — Multi-select chips for topics
- `level_selection_screen.dart` — Single-select for current level
- `goal_selection_screen.dart` — Single-select for learning goal
- `post_length_screen.dart` — Single-select for post duration
- `learning_style_screen.dart` — Single-select for preferred style

### Feedback System (Future Enhancement)
Add 👍/👎 feedback on practae content to refine agent preferences over time:
- Track feedback in `PractaeModel`
- Use feedback data to adjust content generation parameters

### Service Updates
- `DraftPlanService` → `DraftAgentService`
- `draft_plan_service.dart` → `draft_agent_service.dart`
- `PractaeGenerationService`: Update comments and variable names referencing "plan" to "agent"

### Import Path Updates
All files importing renamed files need import path updates - handled via find/replace after file renames.

### Regenerate Hive Adapters
After renaming `AgentLocalEntity`, run `flutter pub run build_runner build` to regenerate the `.g.dart` file with correct adapter names.

## Notes
- **Hive Migration**: The Hive box name change (`learnPlan` → `agent`) and model structure change will require a data migration or the app will lose existing data. Consider keeping the box name as `learnPlan` internally or adding migration logic.
- **Breaking Change**: Replacing `roadmap` with `preferredContent` is a structural change - existing data won't be compatible without migration.
- **Generated Code**: The `learn_plan_local_entity.g.dart` is generated by Hive - after renaming the entity class and updating fields, regenerate with build_runner.
- Order of operations: Rename files first, then update class names and structure, then fix imports.
- Use IDE refactoring tools where possible to catch all references.
