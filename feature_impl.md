# Feature Implementation Plan: AI-Generated Practae Content

## Overview
Generate Practae content (toLearn, content, duration) using Gemini AI instead of static defaults. The `PractaeGenerationService` will use a new `PractaeContentService` (extending `BaseGeminiService`) to generate intelligent, contextual learning content based on the LearnPlan's roadmap and summary.

## Key Design Decisions

### Problem: AI doesn't know which roadmap items are completed
**Solution:** Add `completedRoadmapIds` field to `LearnPlanModel` to track progress through the roadmap.

### Problem: PractaeModel title is ambiguous
**Solution:** Split into two fields:
- `planTitle`: The LearnPlan's title (e.g., "Learn Flutter")
- `title`: The specific practae title (e.g., "Understanding Widgets")

## Proposed Architecture

```
LearnPlan (has roadmap, completedRoadmapIds)
        ↓
PractaeGenerationService
        ↓
PractaeContentService (extends BaseGeminiService)
        ↓
AI receives: { roadmap, completedIds, planTitle }
        ↓
AI generates: { title, toLearn, content, duration, currentRoadmapId }
        ↓
PractaeModel created + LearnPlan.completedRoadmapIds updated
```

## Implementation Steps

### Step 1: Update LearnPlanModel

**File:** `lib/shared/domain/models/learn_plan_model.dart`

```dart
class LearnPlanModel with EquatableMixin {
  // ... existing fields
  final List<String> completedRoadmapIds; // NEW: Track completed roadmap items

  const LearnPlanModel({
    // ... existing
    this.completedRoadmapIds = const [],
  });

  // ... copyWith updated
}
```

### Step 2: Update LearnPlanLocalEntity

**File:** `lib/shared/domain/entities/local/learn_plan_local_entity.dart`

```dart
@HiveField(X) // next available field index
final List<String> completedRoadmapIds;
```

### Step 3: Update PractaeModel

**File:** `lib/shared/domain/models/practae_model.dart`

```dart
class PractaeModel with EquatableMixin {
  final String id;
  final String planTitle;  // NEW: LearnPlan's title
  final String title;      // RENAMED: Specific practae/article title
  final String toLearn;
  final ContentData content;
  final Duration duration;
  final DateTime date;
  final PractaeProgress progress;
  final String? learnPlanId;
  final String? roadmapId; // NEW: Which roadmap item this practae covers

  // ... constructor and copyWith
}
```

### Step 4: Update PractaeLocalEntity

**File:** `lib/shared/domain/entities/local/practae_local_entity.dart`

```dart
@HiveField(1)
final String planTitle;  // NEW

@HiveField(2) 
final String title;      // Was just 'title'

@HiveField(8) // NEW field
final String? roadmapId;
```

### Step 5: Create GeneratePractaeContentFunction

**File:** `lib/shared/ai/functions/generate_practae_content_function.dart`

```dart
class GeneratePractaeContentFunction extends BaseFunctionCall {
  GeneratePractaeContentFunction() 
    : super('generate_practae_content', isClientSide: false);

  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      name,
      'Generate learning content for a daily practae session',
      parameters: {
        'roadmapId': Schema.string(
          description: 'The ID of the roadmap item this content covers',
        ),
        'title': Schema.string(
          description: 'Title for this practae session (the topic being learned)',
        ),
        'toLearn': Schema.string(
          description: 'A concise one-line description of what the user will learn',
        ),
        'durationMinutes': Schema.integer(
          description: 'Recommended duration in minutes (5-60)',
        ),
        'contentType': Schema.enumString(
          description: 'Type of content to generate',
          enumValues: ['article', 'section'],
        ),
        'articleTitle': Schema.string(nullable: true, ...),
        'articleBody': Schema.string(nullable: true, ...),
        'sections': Schema.array(nullable: true, ...),
      },
    );
  }

  @override
  Future<Map<String, dynamic>> handleCall(Map<String, dynamic> args) async {
    return {'success': true, ...args};
  }
}
```

### Step 6: Create PractaeContentResult Model

**File:** `lib/shared/ai/models/practae_content_result.dart`

```dart
class PractaeContentResult {
  final String roadmapId;  // Which roadmap item this covers
  final String title;
  final String toLearn;
  final Duration duration;
  final ContentData content;

  const PractaeContentResult({...});

  factory PractaeContentResult.fromFunctionResponse(Map<String, dynamic> data) {
    final contentType = data['contentType'] as String;
    ContentData content;
    
    if (contentType == 'article') {
      content = ArticleContentData(...);
    } else {
      content = SectionContentData(...);
    }
    
    return PractaeContentResult(
      roadmapId: data['roadmapId'],
      title: data['title'],
      toLearn: data['toLearn'],
      duration: Duration(minutes: data['durationMinutes']),
      content: content,
    );
  }
}
```

### Step 7: Create PractaeContentService

**File:** `lib/shared/ai/services/practae_content_service.dart`

```dart
class PractaeContentService extends BaseGeminiService {
  @override
  List<BaseFunctionCall> get functionDeclarations => [
    GeneratePractaeContentFunction(),
  ];

  Future<void> init() async {
    final systemPrompt = await rootBundle.loadString(
      'assets/prompts/practae_content_system.txt'
    );
    await initialize(
      systemPromptText: systemPrompt,
      modelName: 'models/gemini-2.0-flash-exp',
    );
  }

  Future<PractaeContentResult> generateContent({
    required String planTitle,
    required String planSummary,
    required List<SectionRoadmapModel> roadmap,
    required List<String> completedRoadmapIds,
  }) async {
    // Build prompt showing roadmap with completed items marked
    final prompt = _buildGenerationPrompt(
      planTitle, planSummary, roadmap, completedRoadmapIds
    );
    
    final response = await sendMessage(prompt);
    return PractaeContentResult.fromFunctionResponse(response);
  }

  String _buildGenerationPrompt(...) {
    // Format roadmap showing: [✓] Completed Item, [ ] Pending Item
    // AI picks next uncompleted item
  }
}
```

### Step 8: Create System Prompt

**File:** `assets/prompts/practae_content_system.txt`

```text
You are a learning content generator for Practae, a daily micro-learning app.

Your job is to generate engaging, bite-sized learning content based on a learning plan's roadmap.

You will receive:
- Plan title and summary
- Full roadmap with items marked as completed or pending
- Your task: Generate content for the NEXT uncompleted roadmap item

Guidelines:
- Pick the first uncompleted roadmap item in sequence
- Content should be digestible in a single session
- Duration: 5-15 min (simple), 15-30 (medium), 30-60 (complex)
- Use clear, simple language
- Include practical examples
- For section content: create 2-4 focused sections
- For article content: comprehensive but concise

Always use the generate_practae_content function with the roadmapId of the item you're covering.
```

### Step 9: Update PractaeGenerationService

**File:** `lib/shared/services/practae_generation_service.dart`

```dart
class PractaeGenerationService {
  final PractaeRepository _practaeRepo;
  final LearnPlanRepository _planRepo;
  final PractaeContentService _contentService;

  PractaeGenerationService(this._practaeRepo, this._planRepo, this._contentService);

  Future<void> _generatePractaeForPlan(LearnPlanModel plan) async {
    final schedule = plan.displayTime.schedule;
    final nextDate = schedule.getNextScheduledDate(DateTime.now());

    // Generate content using AI (knows which items are completed)
    final contentResult = await _contentService.generateContent(
      planTitle: plan.title,
      planSummary: plan.viewSummary,
      roadmap: plan.roadmap,
      completedRoadmapIds: plan.completedRoadmapIds,
    );

    final practae = PractaeModel(
      id: const Uuid().v4(),
      planTitle: plan.title,           // LearnPlan's title
      title: contentResult.title,       // AI-generated practae title
      toLearn: contentResult.toLearn,
      content: contentResult.content,
      duration: contentResult.duration,
      date: nextDate,
      progress: PractaeProgress.notStarted,
      learnPlanId: plan.id,
      roadmapId: contentResult.roadmapId,
    );

    await _practaeRepo.create(practae);
  }

  /// Called when practae is completed - update plan's completedRoadmapIds
  Future<void> onPractaeCompleted(PractaeModel completedPractae) async {
    if (completedPractae.learnPlanId == null) return;

    // Update plan's completed roadmap IDs
    if (completedPractae.roadmapId != null) {
      final plan = await _planRepo.get(completedPractae.learnPlanId!);
      if (plan != null) {
        final updatedPlan = plan.copyWith(
          completedRoadmapIds: [...plan.completedRoadmapIds, completedPractae.roadmapId!],
        );
        await _planRepo.update(updatedPlan);
      }
    }

    // Generate next practae
    await ensurePlanHasUpcomingPractae(completedPractae.learnPlanId!);
  }
}
```

### Step 10: Register in DI

**File:** `lib/di.dart`

```dart
gi.registerSingletonAsync<PractaeContentService>(() async {
  final service = PractaeContentService();
  await service.init();
  return service;
});

gi.registerLazySingleton<PractaeGenerationService>(
  () => PractaeGenerationService(
    gi<PractaeRepository>(), 
    gi<LearnPlanRepository>(),
    gi<PractaeContentService>(),
  ),
);
```

## Files to Create
1. `lib/shared/ai/services/practae_content_service.dart`
2. `lib/shared/ai/functions/generate_practae_content_function.dart`
3. `lib/shared/ai/models/practae_content_result.dart`
4. `assets/prompts/practae_content_system.txt`

## Files to Modify
1. `lib/shared/domain/models/learn_plan_model.dart` - Add completedRoadmapIds
2. `lib/shared/domain/entities/local/learn_plan_local_entity.dart` - Add HiveField
3. `lib/shared/domain/models/practae_model.dart` - Add planTitle, keep title, add roadmapId
4. `lib/shared/domain/entities/local/practae_local_entity.dart` - Update fields
5. `lib/shared/services/practae_generation_service.dart` - Use AI service
6. `lib/di.dart` - Register new service

## Data Flow Example

```
1. User creates LearnPlan "Learn Flutter" with roadmap:
   - [Section 1] Basics: Widgets, State, Layouts
   - [Section 2] Advanced: Navigation, HTTP, State Management

2. First practae generated:
   - AI sees: completedRoadmapIds = []
   - AI picks: "Widgets" (first item)
   - Returns: { roadmapId: "widgets-id", title: "Understanding Widgets", ... }

3. User completes first practae:
   - plan.completedRoadmapIds = ["widgets-id"]
   - Next practae generated for "State"

4. And so on through the roadmap...
```

## Edge Cases
1. **All roadmap items completed:** Generate review/recap content
2. **AI Service Failure:** Fallback to basic content from next uncompleted item
3. **Empty Roadmap:** Generate intro content from plan summary

---

## Feature: Practae Content View Page

### Overview
When users tap on a practae item in the Today's tab, they should be routed to a dedicated content view page. The UI adapts based on the content type (article vs section).

### Navigation Flow
```
Today's Tab (Practae List)
        ↓ (tap item)
PractaeContentPage
        ↓
[Article Content]     OR     [Section Content]
- Full article view          - Horizontal scrollable list
                             - Progress/status indicators
```

### Implementation Details

#### Route Definition
**File:** `lib/routing/app_router.dart`

```dart
GoRoute(
  path: '/practae/:id',
  name: 'practaeContent',
  builder: (context, state) {
    final practaeId = state.pathParameters['id']!;
    return PractaeContentPage(practaeId: practaeId);
  },
),
```

#### PractaeContentPage
**File:** `lib/features/practae/presentation/pages/practae_content_page.dart`

```dart
class PractaeContentPage extends StatelessWidget {
  final String practaeId;

  const PractaeContentPage({super.key, required this.practaeId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PractaeContentCubit(gi())..loadPractae(practaeId),
      child: const PractaeContentView(),
    );
  }
}

class PractaeContentView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PractaeContentCubit, PractaeContentState>(
      builder: (context, state) {
        final practae = state.practae;
        if (practae == null) return const LoadingIndicator();

        return Scaffold(
          appBar: AppBar(title: Text(practae.title)),
          body: switch (practae.content) {
            ArticleContentData article => ArticleContentView(article: article),
            SectionContentData sections => SectionContentView(sections: sections),
          },
        );
      },
    );
  }
}
```

#### Article Content View
**File:** `lib/features/practae/presentation/widgets/article_content_view.dart`

```dart
class ArticleContentView extends StatelessWidget {
  final ArticleContentData article;

  const ArticleContentView({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(article.title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          Text(article.body, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}
```

#### Section Content View (Horizontal List with Status)
**File:** `lib/features/practae/presentation/widgets/section_content_view.dart`

```dart
class SectionContentView extends StatelessWidget {
  final SectionContentData sections;

  const SectionContentView({super.key, required this.sections});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Progress indicator
        Padding(
          padding: const EdgeInsets.all(16),
          child: SectionProgressIndicator(
            total: sections.sections.length,
            completed: sections.completedCount,
          ),
        ),
        // Horizontal scrollable section list
        SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: sections.sections.length,
            itemBuilder: (context, index) {
              final section = sections.sections[index];
              return SectionCard(
                section: section,
                index: index,
                isCompleted: index < sections.completedCount,
                onTap: () => _openSection(context, section),
              );
            },
          ),
        ),
        // Current section content expanded below
        Expanded(
          child: SectionDetailView(
            section: sections.currentSection,
          ),
        ),
      ],
    );
  }
}
```

#### Section Card Widget
**File:** `lib/features/practae/presentation/widgets/section_card.dart`

```dart
class SectionCard extends StatelessWidget {
  final SectionItem section;
  final int index;
  final bool isCompleted;
  final VoidCallback onTap;

  const SectionCard({...});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(right: 12),
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 150,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status indicator
              Row(
                children: [
                  Icon(
                    isCompleted ? Icons.check_circle : Icons.circle_outlined,
                    color: isCompleted ? Colors.green : Colors.grey,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text('Section ${index + 1}'),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                section.title,
                style: Theme.of(context).textTheme.titleSmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              // View status
              Text(
                isCompleted ? 'Completed' : 'Not started',
                style: TextStyle(
                  color: isCompleted ? Colors.green : Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

### Files to Create
1. `lib/features/practae/presentation/pages/practae_content_page.dart`
2. `lib/features/practae/presentation/widgets/article_content_view.dart`
3. `lib/features/practae/presentation/widgets/section_content_view.dart`
4. `lib/features/practae/presentation/widgets/section_card.dart`
5. `lib/features/practae/presentation/widgets/section_progress_indicator.dart`
6. `lib/features/practae/presentation/cubit/practae_content_cubit.dart`

### Files to Modify
1. `lib/routing/app_router.dart` - Add practae content route
2. `lib/features/today/presentation/widgets/practae_list_item.dart` - Add navigation on tap

### Navigation from Today's Tab
```dart
// In practae_list_item.dart or today's tab widget
onTap: () {
  context.pushNamed('practaeContent', pathParameters: {'id': practae.id});
}
```
