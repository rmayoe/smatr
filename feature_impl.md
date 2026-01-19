# Feature Implementation: Link LearnPlan to UI

## Overview
Add a "Create" button in the chat screen's AppBar (top right) to create a demo LearnPlan, and display all LearnPlans in the Plan tab on the homepage using BLoC pattern.

---

## Files to Create

### 1. LearnPlan BLoC (`lib/features/plan/blocs/`)

**File**: `learn_plan_state.dart`
```dart
part of 'learn_plan_bloc.dart';

class LearnPlanState with EquatableMixin {
  final List<LearnPlanModel> plans;
  final CubitStatus status;

  const LearnPlanState({
    required this.plans,
    this.status = CubitStatus.initial,
  });

  @override
  List<Object?> get props => [plans, status];

  LearnPlanState copyWith({
    List<LearnPlanModel>? plans,
    CubitStatus? status,
  }) {
    return LearnPlanState(
      plans: plans ?? this.plans,
      status: status ?? this.status,
    );
  }
}
```

**File**: `learn_plan_bloc.dart`
```dart
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/di.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/shared/data/repositories/learn_plan_repository.dart';
import 'package:practae/shared/domain/models/learn_plan_model.dart';

part 'learn_plan_state.dart';

class LearnPlanBloc extends Cubit<LearnPlanState> {
  LearnPlanBloc() : super(const LearnPlanState(plans: [], status: CubitStatus.initial));

  final _repo = gi<LearnPlanRepository>();

  Future<void> loadPlans() async {
    emit(state.copyWith(status: CubitStatus.loading));
    final plans = _repo.getAll();
    emit(state.copyWith(plans: plans, status: CubitStatus.success));
  }

  Future<void> createPlan(LearnPlanModel plan) async {
    await _repo.create(plan);
    await loadPlans();
  }

  Future<void> deletePlan(String id) async {
    await _repo.delete(id);
    await loadPlans();
  }
}
```

---

### 2. Demo LearnPlan Helper (`lib/shared/utils/demo_data.dart`)

```dart
import 'package:practae/shared/domain/enums/chat_type.dart';
import 'package:practae/shared/domain/models/ai_summary_model.dart';
import 'package:practae/shared/domain/models/chat_history_model.dart';
import 'package:practae/shared/domain/models/display_time_model.dart';
import 'package:practae/shared/domain/models/learn_plan_model.dart';
import 'package:practae/shared/domain/models/roadmap_model.dart';
import 'package:practae/shared/domain/models/section_roadmap_model.dart';
import 'package:uuid/uuid.dart';

class DemoData {
  static LearnPlanModel createDemoLearnPlan() {
    final uuid = const Uuid();
    return LearnPlanModel(
      id: uuid.v4(),
      title: 'Learn Flutter Basics',
      chats: [
        ChatHistoryModel(
          id: uuid.v4(),
          chatType: ChatType.user,
          message: 'I want to learn Flutter',
        ),
        ChatHistoryModel(
          id: uuid.v4(),
          chatType: ChatType.ai,
          message: 'Great choice! Let me create a learning plan for you.',
        ),
      ],
      summary: const AISummaryModel(
        summary: 'A comprehensive guide to Flutter development',
        important: 'Focus on widgets and state management',
      ),
      displayTime: DisplayTimeModel(
        startDateTime: DateTime.now(),
        recurrenceRule: 'FREQ=DAILY',
        endDate: DateTime.now().add(const Duration(days: 30)),
      ),
      viewSummary: 'Everyday • 30 days',
      roadmap: [
        SectionRoadmapModel(
          id: uuid.v4(),
          title: 'Getting Started',
          desc: 'Setup and basics',
          roadmaps: [
            RoadmapModel(id: uuid.v4(), title: 'Install Flutter SDK', desc: 'Download and configure Flutter'),
            RoadmapModel(id: uuid.v4(), title: 'Create First App', desc: 'Build hello world app'),
          ],
        ),
        SectionRoadmapModel(
          id: uuid.v4(),
          title: 'Widgets Deep Dive',
          desc: 'Understanding Flutter widgets',
          roadmaps: [
            RoadmapModel(id: uuid.v4(), title: 'Stateless Widgets', desc: 'Immutable UI components'),
            RoadmapModel(id: uuid.v4(), title: 'Stateful Widgets', desc: 'Dynamic UI with state'),
          ],
        ),
      ],
      streakCount: 0,
    );
  }
}
```

---

## Files to Modify

### 3. Update `chat_screen.dart`

Add create button to AppBar actions:
```dart
appBar: AppBar(
  // ... existing code
  actions: [
    IconButton(
      icon: const Icon(Icons.add_circle_outline, color: AppColors.coral, size: 28),
      onPressed: () {
        context.read<LearnPlanBloc>().createPlan(DemoData.createDemoLearnPlan());
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Demo plan created!'),
            backgroundColor: AppColors.coral,
          ),
        );
      },
    ),
    const SizedBox(width: 8),
  ],
),
```

---

### 4. Update `plan_section.dart`

Replace hardcoded cards with BlocBuilder:
```dart
class PlanSection extends StatelessWidget {
  const PlanSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LearnPlanBloc, LearnPlanState>(
      builder: (context, state) {
        if (state.status == CubitStatus.loading) {
          return const SliverToBoxAdapter(
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (state.plans.isEmpty) {
          return SliverToBoxAdapter(child: _EmptyPlanState());
        }
        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final plan = state.plans[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: PlanCard(
                  id: plan.id,
                  title: plan.title,
                  subtitle: plan.viewSummary,
                  onTap: () => context.push(AppRoute.planDetail.route(id: plan.id)),
                ),
              );
            },
            childCount: state.plans.length,
          ),
        );
      },
    );
  }
}

class _EmptyPlanState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            Icon(Icons.calendar_today_outlined, size: 64, color: AppColors.gray50),
            const SizedBox(height: 16),
            Text('No plans yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.darkGray6)),
            const SizedBox(height: 8),
            Text('Start a chat to create your first learning plan', style: TextStyle(color: AppColors.darkGray7), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
```

---

### 5. Provide BLoC at App Level (`lib/app/app.dart`)

Wrap MaterialApp with BlocProvider:
```dart
BlocProvider<LearnPlanBloc>(
  create: (_) => LearnPlanBloc()..loadPlans(),
  child: MaterialApp.router(...),
),
```

---

## Implementation Order

1. Create `lib/features/plan/blocs/learn_plan_state.dart`
2. Create `lib/features/plan/blocs/learn_plan_bloc.dart`
3. Create `lib/shared/utils/demo_data.dart`
4. Modify `lib/features/chat/screens/chat_screen.dart` - add create button
5. Modify `lib/features/home/sections/plan_section.dart` - use BlocBuilder
6. Modify `lib/app/app.dart` - provide LearnPlanBloc

---

## Expected Behavior

1. User opens chat screen → sees "+" button in top-right AppBar
2. User taps "+" → demo LearnPlan created → snackbar confirms
3. User navigates to Home → Plan tab → sees new plan in list
4. Empty state shown when no plans exist

---

Review the plan above. Say **'proceed'**, **'start now'**, or **'lezgo'** to begin implementation.
