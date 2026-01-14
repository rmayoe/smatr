# Feature Implementation: LearnPlan & Practae Repositories

## Overview
Implement two repositories (`LearnPlanRepository` and `PractaeRepository`) with their associated domain models, entities, enums, and BLoC pattern following the architecture extracted from `chat_board/lib`.

## Architecture Pattern (from chat_board)
```
lib/
├── shared/
│   ├── data/
│   │   ├── datasource/       # Hive datastore
│   │   └── repositories/     # Repository implementations
│   └── domain/
│       ├── entities/
│       │   └── local/        # Hive local entities with .g.dart
│       ├── enums/            # Domain enums
│       └── models/           # Data models (pure Dart classes)
├── features/
│   └── [feature]/
│       ├── blocs/            # Cubit/BLoC files
│       ├── screens/          # UI screens
│       └── widgets/          # Feature-specific widgets
```

---

## Files to Create

### 1. Enums
**File**: `lib/shared/domain/enums/practae_progress.dart`
```dart
enum PractaeProgress {
  notStarted,
  inProgress,
  completed;
  // ... helper methods
}
```

**File**: `lib/shared/domain/enums/view_type.dart`
```dart
enum ViewType {
  article,
  section;
}
```

**File**: `lib/shared/domain/enums/chat_type.dart`
```dart
enum ChatType {
  user,
  ai;
}
```

---

### 2. Models (`lib/shared/domain/models/`)

**File**: `practae_model.dart`
```dart
class PractaeModel {
  final String id;
  final String title;
  final String toLearn;
  final ContentModel content;
  final Duration duration;
  final DateTime date;
  final PractaeProgress progress;
  // ... constructor, copyWith, props
}
```

**File**: `content_model.dart`
```dart
class ContentModel {
  final String id;
  final ViewType viewType;
  final List<SectionModel> sections;
  // ...
}
```

**File**: `section_model.dart`
```dart
class SectionModel {
  final String id;
  final String title;
  final String description;
  final String content; // MD parseable
  // ...
}
```

**File**: `learn_plan_model.dart`
```dart
class LearnPlanModel {
  final String id;
  final String title;
  final List<ChatHistoryModel> chats;
  final AISummaryModel summary;
  final DisplayTimeModel displayTime;
  final String viewSummary;
  final List<SectionRoadmapModel> roadmap;
  final int streakCount;
  // ...
}
```

**File**: `chat_history_model.dart`
```dart
class ChatHistoryModel {
  final String id;
  final ChatType chatType;
  final String message;
  // ...
}
```

**File**: `ai_summary_model.dart`
```dart
class AISummaryModel {
  final String summary;
  final String important;
  // ...
}
```

**File**: `display_time_model.dart`
```dart
class DisplayTimeModel {
  final DateTime startDateTime;
  final String? recurrenceRule; // iCal RRULE format
  final DateTime? endDate;
  // ...
}
```

**File**: `section_roadmap_model.dart`
```dart
class SectionRoadmapModel {
  final String id;
  final String title;
  final String desc;
  final List<RoadmapModel> roadmaps;
  // ...
}
```

**File**: `roadmap_model.dart`
```dart
class RoadmapModel {
  final String id;
  final String title;
  final String desc;
  // ...
}
```

---

### 3. Local Entities (`lib/shared/domain/entities/local/`)

**File**: `practae_local_entity.dart`
```dart
@HiveType(typeId: 10)
class PractaeLocalEntity {
  @HiveField(0) final String id;
  @HiveField(1) final String title;
  @HiveField(2) final String toLearn;
  @HiveField(3) final ContentLocalEntity content;
  @HiveField(4) final int durationMinutes;
  @HiveField(5) final DateTime date;
  @HiveField(6) final int progressIndex;
  
  // fromModel, toModel
}
```

**File**: `content_local_entity.dart`
```dart
@HiveType(typeId: 11)
class ContentLocalEntity { ... }
```

**File**: `section_local_entity.dart`
```dart
@HiveType(typeId: 12)
class SectionLocalEntity { ... }
```

**File**: `learn_plan_local_entity.dart`
```dart
@HiveType(typeId: 20)
class LearnPlanLocalEntity { ... }
```

**File**: `chat_history_local_entity.dart`
```dart
@HiveType(typeId: 21)
class ChatHistoryLocalEntity { ... }
```

**File**: `ai_summary_local_entity.dart`
```dart
@HiveType(typeId: 22)
class AISummaryLocalEntity { ... }
```

**File**: `display_time_local_entity.dart`
```dart
@HiveType(typeId: 23)
class DisplayTimeLocalEntity { ... }
```

**File**: `section_roadmap_local_entity.dart`
```dart
@HiveType(typeId: 24)
class SectionRoadmapLocalEntity { ... }
```

**File**: `roadmap_local_entity.dart`
```dart
@HiveType(typeId: 25)
class RoadmapLocalEntity { ... }
```

---

### 4. Repositories (`lib/shared/data/repositories/`)

**File**: `practae_repository.dart`
```dart
@singleton
class PractaeRepository {
  final DatastoreBox<PractaeLocalEntity> _box;
  final AuthService _auth;

  PractaeRepository(this._box, this._auth);

  @factoryMethod
  static Future<PractaeRepository> init() async { ... }

  Future<PractaeModel> get(String id) async { ... }
  Future<void> create(PractaeModel practae) async { ... }
  Future<void> update(PractaeModel practae) async { ... }
  Future<void> delete(String id) async { ... }
  Future<List<PractaeModel>> getAll() async { ... }
}
```

**File**: `learn_plan_repository.dart`
```dart
@singleton
class LearnPlanRepository {
  final DatastoreBox<LearnPlanLocalEntity> _box;
  final AuthService _auth;

  LearnPlanRepository(this._box, this._auth);

  @factoryMethod
  static Future<LearnPlanRepository> init() async { ... }

  Future<LearnPlanModel> get(String id) async { ... }
  Future<void> create(LearnPlanModel plan) async { ... }
  Future<void> update(LearnPlanModel plan) async { ... }
  Future<void> delete(String id) async { ... }
  Future<List<LearnPlanModel>> getAll() async { ... }
  Future<void> addChat(String planId, ChatHistoryModel chat) async { ... }
  Future<void> updateStreak(String planId, int count) async { ... }
}
```

---

### 5. Update Datastore Config

**File**: `lib/shared/data/datasource/hive/datastore.dart` (modify)
- Add `DatastoreDataString.practae` and `DatastoreDataString.learnPlan`
- Register adapters for all new entities

---

### 6. Optional: BLoCs (for later use)

**File**: `lib/features/practae/blocs/practae_bloc.dart`
```dart
class PractaeBloc extends Cubit<PractaeState> {
  final _repo = gi<PractaeRepository>();
  // load, create, update, delete methods
}
```

**File**: `lib/features/learn_plan/blocs/learn_plan_bloc.dart`
```dart
class LearnPlanBloc extends Cubit<LearnPlanState> {
  final _repo = gi<LearnPlanRepository>();
  // load, create, update, delete, addChat methods
}
```

---

## Implementation Order
1. Create enums (3 files)
2. Create models (9 files)
3. Create local entities (9 files)
4. Create/update datastore config
5. Create repositories (2 files)
6. Run `flutter pub run build_runner build` to generate Hive adapters
7. (Optional) Create BLoCs

---

## Dependencies Required
Ensure `pubspec.yaml` has:
- `hive` / `hive_flutter`
- `equatable`
- `flutter_bloc`
- `injectable`
- `build_runner` (dev)
- `hive_generator` (dev)

---

Review the plan above. Say **'proceed'**, **'start now'**, or **'lezgo'** to begin implementation.
