# Implementation Plan: LearnPlan to Agent Rename Refactor

## Overview
Complete refactor of "LearnPlan" terminology to "Agent" throughout the codebase. Includes structural changes: removing chat history, display time, roadmap, completed roadmap IDs, and replacing with simplified `preferredContent` list. Adds new onboarding flow with 5-step personalization screens after agent name entry.

## Files to Create/Modify/Rename

### Phase 1: File Renames (7 files)
```
lib/shared/domain/models/learn_plan_model.dart → agent_model.dart
lib/shared/data/repositories/learn_plan_repository.dart → agent_repository.dart
lib/features/plan/blocs/learn_plan_bloc.dart → agent_bloc.dart
lib/features/plan/blocs/learn_plan_state.dart → agent_state.dart
lib/shared/domain/entities/local/learn_plan_local_entity.dart → agent_local_entity.dart
lib/shared/domain/entities/local/learn_plan_local_entity.g.dart → agent_local_entity.g.dart
test/fixtures/learn_plan_fixtures.dart → agent_fixtures.dart
lib/features/plan/services/draft_plan_service.dart → draft_agent_service.dart
lib/shared/ai/functions/create_plan_function.dart → create_agent_function.dart
lib/shared/ai/functions/preview_plan_function.dart → preview_agent_function.dart
```

### Phase 2: Folder Rename
```
lib/features/plan/ → lib/features/agent/
  ├── blocs/ (renamed files from phase 1)
  ├── screens/
  │   ├── plan_detail_screen.dart → agent_detail_screen.dart
  │   └── onboarding/ (NEW DIRECTORY)
  │       ├── agent_name_screen.dart (NEW)
  │       ├── topic_selection_screen.dart (NEW)
  │       ├── level_selection_screen.dart (NEW)
  │       ├── goal_selection_screen.dart (NEW)
  │       ├── post_length_screen.dart (NEW)
  │       ├── learning_style_screen.dart (NEW)
  │       └── onboarding_nav.dart (NEW - navigation controller)
  └── services/
      ├── draft_agent_service.dart (from phase 1)
      └── (other service renames)
```

### Phase 3: Model Structure Changes

#### AgentModel (was LearnPlanModel)
```dart
class AgentModel with EquatableMixin {
  final String id;
  final String title;
  // REMOVED: List<ChatHistoryModel> chats;
  final AISummaryModel summary;
  // REMOVED: DisplayTimeModel displayTime;
  // REMOVED: String viewSummary;
  // REMOVED: List<SectionRoadmapModel> roadmap;
  // REMOVED: int streakCount;
  // REMOVED: List<String> completedRoadmapIds;
  
  // NEW FIELDS
  final List<String> preferredContent;  // Interested subtopics
  final List<PersonalizeDataModel>? personalization;  // Dynamic Q&A from onboarding
  final bool isRetired;  // For Active/Retired filtering
  
  const AgentModel({
    required this.id,
    required this.title,
    required this.summary,
    required this.preferredContent,
    this.personalization,
    this.isRetired = false,
  });
  
  AgentModel copyWith({
    String? id,
    String? title,
    AISummaryModel? summary,
    List<String>? preferredContent,
    List<PersonalizeDataModel>? personalization,
    bool? isRetired,
  }) { ... }
}
```

#### AgentLocalEntity (was LearnPlanLocalEntity)
Update Hive entity to match new AgentModel fields:
```dart
@HiveType(typeId: X)  // dont Keep same typeId for Hive if possible
class AgentLocalEntity {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String title;
  
  @HiveField(2)
  final String summary;
  
  // NEW FIELDS
  @HiveField(3)
  final List<String> preferredContent;
  
  @HiveField(4)
  final List<PersonalizeDataModel>? personalization;
  
  @HiveField(5)
  final bool isRetired;
  
  // ... rest of implementation
}
```

### Phase 4: Repository Updates

#### AgentRepository (was LearnPlanRepository)
```dart
abstract class IAgentRepository {
  Future<void> create(AgentModel agent);
  Future<void> update(AgentModel agent);
  Future<void> delete(String id);
  Future<AgentModel?> get(String id);
  List<AgentModel> getAll();
  List<AgentModel> getActive();  // NEW: isRetired == false
  List<AgentModel> getRetired();  // NEW: isRetired == true
}

class AgentRepository implements IAgentRepository {
  // Implement all methods above
  // Update datastore reference: DatastoreDataString.agent (was learnPlan)
}
```

### Phase 5: Bloc/State Updates

#### AgentBloc (was LearnPlanBloc)
```dart
class AgentBloc extends Cubit<AgentState> {
  AgentBloc() : super(const AgentState(agents: [], status: CubitStatus.initial));
  
  final _repo = gi<AgentRepository>();
  
  Future<void> loadAgents() async { ... }
  Future<void> createAgent(AgentModel agent) async { ... }
  Future<void> updateAgent(AgentModel agent) async { ... }
  Future<void> deleteAgent(String id) async { ... }
  
  // NEW: Filter methods
  List<AgentModel> getActiveAgents() => _repo.getActive();
  List<AgentModel> getRetiredAgents() => _repo.getRetired();
}
```

#### AgentState (was LearnPlanState)
```dart
class AgentState extends Equatable {
  final List<AgentModel> agents;
  final CubitStatus status;
  
  const AgentState({
    required this.agents,
    required this.status,
  });
  
  AgentState copyWith({
    List<AgentModel>? agents,
    CubitStatus? status,
  }) { ... }
  
  @override
  List<Object?> get props => [agents, status];
}
```

### Phase 6: UI Updates

#### AgentsScreen Updates
```dart
class AgentsScreen extends StatefulWidget {
  final VoidCallback onCreatePressed;
  const AgentsScreen({super.key, required this.onCreatePressed});
  
  @override
  State<AgentsScreen> createState() => _AgentsScreenState();
}

class _AgentsScreenState extends State<AgentsScreen> {
  // NEW STATE
  String _filterMode = 'active';  // 'active' or 'retired'
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            // NEW: Top bar with title, search, filters
            _AgentTopBar(
              onFilterChanged: (mode) {
                setState(() => _filterMode = mode);
              },
              onSearchPressed: () { /* TODO: Search */ },
            ),
            
            // NEW: Filter tabs
            _FilterTabs(
              selected: _filterMode,
              onTabSelected: (mode) {
                setState(() => _filterMode = mode);
              },
            ),
            
            // Agents list
            Expanded(
              child: BlocBuilder<AgentBloc, AgentState>(
                builder: (context, state) {
                  final agents = _filterMode == 'active' 
                    ? state.agents.where((a) => !a.isRetired).toList()
                    : state.agents.where((a) => a.isRetired).toList();
                  
                  if (agents.isEmpty) {
                    return const _EmptyState();
                  }
                  
                  return ListView.builder(
                    itemCount: agents.length,
                    itemBuilder: (context, index) => AgentCard(
                      agent: agents[index],
                    ),
                  );
                },
              ),
            ),
            
            // NEW: Bottom button
            _NewAgentButton(onPressed: onCreatePressed),
          ],
        ),
      ),
    );
  }
}
```

New widgets:
```dart
// _AgentTopBar: Shows "Smart Agents" title + search icon
class _AgentTopBar extends StatelessWidget { ... }

// _FilterTabs: "Active" / "Retired" pill buttons
class _FilterTabs extends StatelessWidget { ... }

// AgentCard: Card from demo_agents.dart design with name, description, stats
class AgentCard extends StatelessWidget { ... }

// _NewAgentButton: Full-width pill button "+ New Agent"
class _NewAgentButton extends StatelessWidget { ... }

// _EmptyState: "No agents yet" state
class _EmptyState extends StatelessWidget { ... }
```

#### New Onboarding Screens (lib/features/agent/screens/onboarding/)

```dart
// agent_name_screen.dart
class AgentNameScreen extends StatefulWidget {
  final Function(String) onNext;
}

// topic_selection_screen.dart
class TopicSelectionScreen extends StatefulWidget {
  final Function(List<String>) onNext;
}

// level_selection_screen.dart
class LevelSelectionScreen extends StatefulWidget {
  final Function(String) onNext;
}

// goal_selection_screen.dart
class GoalSelectionScreen extends StatefulWidget {
  final Function(String) onNext;
}

// post_length_screen.dart
class PostLengthScreen extends StatefulWidget {
  final Function(String) onNext;
}

// learning_style_screen.dart
class LearningStyleScreen extends StatefulWidget {
  final Function(String) onNext;
  final Function() onComplete;
}
```

#### Routing Updates
```dart
// routing/routes/route.dart
// Update route definitions:
// AppRoute.planDetail → AppRoute.agentDetail
// Create chat flow that triggers onboarding screens
```

### Phase 7: AI Function Updates

#### Functions to Delete
```
lib/shared/ai/functions/update_roadmap_function.dart
lib/shared/ai/functions/edit_roadmap_section_function.dart
lib/shared/ai/functions/show_roadmap_ui_function.dart
lib/shared/ai/functions/show_roadmap_prompt_ui_function.dart
```

#### CreateAgentFunction (was CreatePlanFunction)
```dart
class CreateAgentFunction extends PlatformFunction {
  CreateAgentFunction() : super('create_agent', isClientSide: false);
  
  @override
  Future<void> call(Map<String, dynamic> args) async {
    // Receives: name, topics, level, goal, postLength, style
    // Creates agent with personalization data
  }
}
```

#### PreviewAgentFunction (was PreviewPlanFunction)
```dart
class PreviewAgentFunction extends PlatformFunction {
  PreviewAgentFunction() : super('preview_agent', isClientSide: true);
  
  // Displays agent summary before creation
}
```

### Phase 8: Prompt Updates

#### assets/prompts/plan_chat_system.txt → agent_chat_system.txt
```
Replace entire flow:
OLD: Chat → Update title → Update schedule → Update roadmap → Create plan
NEW: Collect name → Collect topics → Collect level → Collect goal → 
     Collect post length → Collect style → Create agent

Update function calls:
- create_learn_plan → create_agent
- Remove: update_roadmap, edit_roadmap_section, show_roadmap_ui, show_roadmap_prompt_ui
```

#### assets/prompts/practae_content_system.txt (Update)
```
Update references to use:
- preferredContent instead of roadmap
- personalization preferences (level, goal, style, tone) for content generation
- Remove: chat history references, display time references
```

### Phase 9: Dependency Injection

#### lib/di.dart
```dart
// Update imports
import 'package:practae/shared/data/repositories/agent_repository.dart';
import 'package:practae/features/agent/blocs/agent_bloc.dart';

// Update registrations
gi.registerSingletonAsync<AgentRepository>(() => AgentRepository.init());

// Update bloc registration
return BlocProvider<AgentBloc>(
  create: (_) => AgentBloc()..loadAgents(),
  child: MaterialApp(...),
);
```

### Phase 10: Other File Updates

#### PractaeLocalEntity & related
```dart
// Update field: learnPlanId → agentId
class PractaeLocalEntity {
  final String? agentId;  // was learnPlanId
  // ... rest of fields
}

// Update in: PractaeModel, PractaeRepository, services
```

#### PractaeGenerationService
```dart
// Update comments and variable names:
// learnPlanId → agentId
// _planRepo → _agentRepo
// final plan → final agent
// All references to "plan" in this context → "agent"
```

#### DraftAgentService (was DraftPlanService)
```dart
class DraftAgentService {
  AgentModel? _draftAgent;  // was _draftPlan
  
  void updateDraft(AgentModel agent) { ... }
  AgentModel? get draft => _draftAgent;
  void clear() => _draftAgent = null;
}
```

#### Database Viewer Screen (debug)
```dart
// Update box names:
// DatastoreDataString.learnPlan.name → DatastoreDataString.agent.name
// LearnPlanLocalEntity → AgentLocalEntity
```

### Phase 11: Datastore Enum Update

#### lib/shared/data/datasource/hive/datastore.dart
```dart
enum DatastoreDataString {
  practae,
  agent  // was learnPlan
}
```

### Phase 12: Test/Fixture Updates

#### test/fixtures/agent_fixtures.dart (was learn_plan_fixtures.dart)
```dart
// Update fixture generation for AgentModel
// Include new fields: preferredContent, isRetired
// Remove: chats, displayTime, roadmap, completedRoadmapIds
```

## Pseudo Code: Agent Creation Flow

```
User taps "+ New Agent" in AgentsScreen
  ↓
Navigate to AgentNameScreen
  ↓ User enters name
  ↓
TopicSelectionScreen (multi-select)
  ↓ User selects topics
  ↓
LevelSelectionScreen (single select: Beginner, Intermediate, Advanced)
  ↓ User selects level
  ↓
GoalSelectionScreen (single select: Basics, Work/school, Exam, Build, Curious)
  ↓ User selects goal
  ↓
PostLengthScreen (single select: 30s, 1min, 3min, 5min)
  ↓ User selects length
  ↓
LearningStyleScreen (single select: Simple explanations, Examples first, Step-by-step, Analogies, Challenges)
  ↓ User confirms
  ↓
Create PersonalizeDataModel list from selections:
  [
    PersonalizeDataModel(question: "Topics", answer: "Programming, Design"),
    PersonalizeDataModel(question: "Level", answer: "Intermediate"),
    PersonalizeDataModel(question: "Goal", answer: "Build something"),
    PersonalizeDataModel(question: "Post length", answer: "3 minutes"),
    PersonalizeDataModel(question: "Style", answer: "Examples first"),
  ]
  ↓
Create AgentModel:
  AgentModel(
    id: uuid(),
    title: name,
    summary: AISummaryModel(...),  // From AI
    preferredContent: [],  // Initially empty, filled by AI
    personalization: [... from above ...],
    isRetired: false,
  )
  ↓
AgentBloc.createAgent(agent)
  ↓
Navigate to AgentsScreen (shows new agent in list)
```

## Expected Behavior

1. **Filtering**: Agents screen shows "Active" by default, can toggle to "Retired"
2. **Agent Card**: Shows avatar, name, description, post count, impression rate
3. **Onboarding**: Sequential screens, each with clear CTA to next step
4. **Data Persistence**: All agent data saved to Hive with new AgentLocalEntity structure
5. **AI Integration**: Personalization data flows to AI prompts for tailored content generation
6. **Retirement**: Agents can be marked as retired (soft delete), hidden from Active tab

## Edge Cases

- Empty personalization list: Handle gracefully when AI questions aren't available
- Hive migration: Old LearnPlan data won't be readable with new AgentLocalEntity — clear local data or add migration
- Search functionality: Prepare UI for future search implementation
- Very long agent names/descriptions: Ensure text overflow handled in AgentCard

## Summary

This refactor transforms the app from a chat-based learning plan builder to a direct agent creation system. Key changes:
- Simpler data model (no chat, no roadmap)
- Quick personalization flow (5 steps)
- Active/Retired agent management
- Updated card-based UI matching demo design
- Modernized AI integration with preference-based content generation
