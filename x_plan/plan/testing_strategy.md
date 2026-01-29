# Testing Strategy Plan

## Overview

A comprehensive testing strategy for the Practae Flutter application covering unit tests, widget tests, integration tests, and BLoC tests.

---

## 🎯 Testing Pyramid

```
        ┌─────────────┐
        │   E2E/UI    │  ← Few (slow, expensive)
        │   Tests     │
        ├─────────────┤
        │  Integration│  ← Some (medium speed)
        │    Tests    │
        ├─────────────┤
        │   Widget    │  ← More (fast)
        │    Tests    │
        ├─────────────┤
        │    Unit     │  ← Many (fastest)
        │    Tests    │
        └─────────────┘
```

---

## 📁 Test Directory Structure

```
test/
├── unit/
│   ├── models/
│   │   ├── practae_model_test.dart
│   │   ├── learn_plan_model_test.dart
│   │   ├── schedule_config_test.dart
│   │   └── time_of_day_model_test.dart
│   ├── services/
│   │   ├── practae_generation_service_test.dart
│   │   └── practae_content_service_test.dart
│   └── utils/
│       └── date_formatting_test.dart
│
├── bloc/
│   ├── todays_bloc_test.dart
│   ├── practae_content_cubit_test.dart
│   └── plan_chat_cubit_test.dart
│
├── widget/
│   ├── today_section_test.dart
│   ├── practae_card_test.dart
│   └── chat_screen_test.dart
│
├── integration/
│   ├── practae_flow_test.dart
│   └── plan_creation_flow_test.dart
│
├── mocks/
│   ├── mock_repositories.dart
│   ├── mock_services.dart
│   └── mock_blocs.dart
│
└── fixtures/
    ├── practae_fixtures.dart
    └── plan_fixtures.dart
```

---

## 1️⃣ Unit Tests

### 1.1 Model Tests

**File: `test/unit/models/practae_model_test.dart`**
```dart
// Test PractaeModel
// - copyWith works correctly
// - Equatable comparison works
// - All fields are properly set

void main() {
  group('PractaeModel', () {
    test('copyWith creates new instance with updated fields', () {
      // Arrange
      final practae = PractaeModel(...);
      
      // Act
      final updated = practae.copyWith(title: 'New Title');
      
      // Assert
      expect(updated.title, 'New Title');
      expect(updated.id, practae.id); // unchanged
    });
    
    test('two models with same props are equal', () { ... });
  });
}
```

**File: `test/unit/models/schedule_config_test.dart`**
```dart
// Test ScheduleConfig
// - getNextScheduledDate returns correct date
// - Default time is 9:00 AM when not specified
// - Daily/Weekly/SpecificDays work correctly

void main() {
  group('ScheduleConfig', () {
    group('getNextScheduledDate', () {
      test('returns tomorrow at 9am when time is null', () {
        final config = ScheduleConfig.daily();
        final now = DateTime(2026, 1, 29, 10, 0);
        
        final result = config.getNextScheduledDate(now);
        
        expect(result.hour, 9);
        expect(result.minute, 0);
      });
      
      test('uses specified time when provided', () { ... });
      
      test('skips to next day if time already passed', () { ... });
    });
  });
}
```

### 1.2 Service Tests

**File: `test/unit/services/practae_generation_service_test.dart`**
```dart
// Test PractaeGenerationService
// - ensurePlanHasUpcomingPractae skips if incomplete exists
// - onPractaeCompleted generates new practae
// - Handles AI service failures with fallback

void main() {
  late PractaeGenerationService service;
  late MockPractaeRepository mockPractaeRepo;
  late MockLearnPlanRepository mockPlanRepo;
  late MockPractaeContentService mockContentService;
  
  setUp(() {
    mockPractaeRepo = MockPractaeRepository();
    mockPlanRepo = MockLearnPlanRepository();
    mockContentService = MockPractaeContentService();
    service = PractaeGenerationService(mockPractaeRepo, mockPlanRepo, mockContentService);
  });
  
  group('ensurePlanHasUpcomingPractae', () {
    test('does nothing when incomplete practae exists', () async {
      // Arrange
      when(mockPractaeRepo.getIncompletePractaeForPlan(any))
          .thenReturn(mockPractae);
      
      // Act
      await service.ensurePlanHasUpcomingPractae('plan-id');
      
      // Assert
      verifyNever(mockPractaeRepo.create(any));
    });
  });
}
```

---

## 2️⃣ BLoC/Cubit Tests

**File: `test/bloc/todays_bloc_test.dart`**
```dart
// Test TodaysBloc
// - loadTodaysSections correctly filters current/upcoming
// - completePractae updates state and generates new practae
// - startPractae updates progress

void main() {
  late TodaysBloc bloc;
  late MockPractaeRepository mockRepo;
  late MockPractaeGenerationService mockGenerationService;
  
  setUp(() {
    // Setup mocks and inject into bloc
  });
  
  blocTest<TodaysBloc, TodaysState>(
    'emits [loading, success] when loadTodaysSections succeeds',
    build: () {
      when(mockRepo.getAll()).thenReturn([...]);
      return TodaysBloc();
    },
    act: (bloc) => bloc.loadTodaysSections(),
    expect: () => [
      TodaysState(status: CubitStatus.loading, ...),
      TodaysState(status: CubitStatus.success, currentPractae: [...], ...),
    ],
  );
  
  blocTest<TodaysBloc, TodaysState>(
    'current contains past incomplete practae',
    build: () {
      when(mockRepo.getAll()).thenReturn([
        createPractae(date: yesterday, progress: notStarted),
      ]);
      return TodaysBloc();
    },
    act: (bloc) => bloc.loadTodaysSections(),
    verify: (bloc) {
      expect(bloc.state.currentPractae.length, 1);
    },
  );
}
```

**File: `test/bloc/practae_content_cubit_test.dart`**
```dart
// Test PractaeContentCubit
// - loadPractae fetches and emits practae
// - selectSection updates currentSectionIndex
// - markSectionCompleted adds to completedSectionIds

blocTest<PractaeContentCubit, PractaeContentState>(
  'emits loaded state with practae when loadPractae succeeds',
  build: () {
    when(mockRepo.get(any)).thenAnswer((_) async => mockPractae);
    return PractaeContentCubit(mockRepo);
  },
  act: (cubit) => cubit.loadPractae('practae-id'),
  expect: () => [
    PractaeContentState(status: loading),
    PractaeContentState(status: loaded, practae: mockPractae),
  ],
);
```

---

## 3️⃣ Widget Tests

**File: `test/widget/today_section_test.dart`**
```dart
// Test TodaySection widget
// - Shows loading indicator when loading
// - Shows empty state when no practae
// - Renders current and upcoming sections
// - Card tap navigates to content screen

void main() {
  testWidgets('shows loading indicator when status is loading', (tester) async {
    // Arrange
    final mockBloc = MockTodaysBloc();
    when(mockBloc.state).thenReturn(TodaysState(status: CubitStatus.loading));
    
    // Act
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<TodaysBloc>.value(
          value: mockBloc,
          child: CustomScrollView(slivers: [TodaySection()]),
        ),
      ),
    );
    
    // Assert
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
  
  testWidgets('shows empty state when no practae', (tester) async {
    // ...
    expect(find.text('No practae scheduled'), findsOneWidget);
  });
  
  testWidgets('renders practae cards for current section', (tester) async {
    // ...
  });
}
```

**File: `test/widget/practae_card_test.dart`**
```dart
// Test _PractaeCard widget
// - Displays title, toLearn, duration, time
// - Tapping navigates to content route

testWidgets('displays practae information correctly', (tester) async {
  final practae = PractaeModel(
    title: 'Test Title',
    toLearn: 'Learn something',
    duration: Duration(minutes: 30),
    date: DateTime(2026, 1, 29, 14, 30),
    ...
  );
  
  await tester.pumpWidget(
    MaterialApp(home: Scaffold(body: _PractaeCard(practae: practae))),
  );
  
  expect(find.text('Test Title'), findsOneWidget);
  expect(find.text('Learn something'), findsOneWidget);
  expect(find.text('30 mins'), findsOneWidget);
  expect(find.text('@2:30pm'), findsOneWidget);
});
```

---

## 4️⃣ Integration Tests

**File: `test/integration/practae_flow_test.dart`**
```dart
// Test complete practae flow
// - User sees practae on home screen
// - User taps to view content
// - User completes practae
// - New practae is generated

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  
  testWidgets('complete practae flow', (tester) async {
    // Setup app with test data
    await tester.pumpWidget(MyApp());
    await tester.pumpAndSettle();
    
    // Find and tap practae card
    final card = find.byType(GestureDetector).first;
    await tester.tap(card);
    await tester.pumpAndSettle();
    
    // Verify content screen
    expect(find.byType(PractaeContentScreen), findsOneWidget);
    
    // Complete practae
    // ...
  });
}
```

---

## 5️⃣ Mock Setup

**File: `test/mocks/mock_repositories.dart`**
```dart
import 'package:mockito/annotations.dart';
import 'package:practae/shared/data/repositories/practae_repository.dart';
import 'package:practae/shared/data/repositories/learn_plan_repository.dart';

@GenerateMocks([
  PractaeRepository,
  LearnPlanRepository,
])
void main() {}
```

**File: `test/fixtures/practae_fixtures.dart`**
```dart
// Test data factories
PractaeModel createPractae({
  String? id,
  String? title,
  DateTime? date,
  PractaeProgress? progress,
  Duration? duration,
}) {
  return PractaeModel(
    id: id ?? 'test-id',
    planTitle: 'Test Plan',
    title: title ?? 'Test Practae',
    toLearn: 'Learn something',
    content: ArticleContentData(id: 'c1', title: 'T', body: 'B'),
    duration: duration ?? Duration(minutes: 15),
    date: date ?? DateTime.now(),
    progress: progress ?? PractaeProgress.notStarted,
  );
}
```

---

## 6️⃣ Dependencies to Add

**pubspec.yaml (dev_dependencies)**
```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  bloc_test: ^9.1.0
  mockito: ^5.4.0
  build_runner: ^2.4.0
  integration_test:
    sdk: flutter
```

---

## 7️⃣ Running Tests

```bash
# Run all unit & widget tests
flutter test

# Run specific test file
flutter test test/unit/models/schedule_config_test.dart

# Run with coverage
flutter test --coverage

# Generate coverage report
genhtml coverage/lcov.info -o coverage/html

# Run integration tests
flutter test integration_test/
```

---

## 📋 Priority Test Order

1. **HIGH** - Unit tests for `ScheduleConfig.getNextScheduledDate()` (core scheduling logic)
2. **HIGH** - BLoC tests for `TodaysBloc` (filtering current/upcoming)
3. **HIGH** - Unit tests for `PractaeGenerationService` (generation logic)
4. **MEDIUM** - Widget tests for `TodaySection` and cards
5. **MEDIUM** - Cubit tests for `PractaeContentCubit`
6. **LOW** - Integration tests for full flows

---

## ✅ Success Criteria

- [ ] 80%+ code coverage on business logic (services, blocs)
- [ ] All model tests pass
- [ ] All BLoC/Cubit tests pass with bloc_test
- [ ] Widget tests cover happy path and error states
- [ ] At least one integration test for main user flow
