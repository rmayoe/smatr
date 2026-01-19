# Feature Implementation: Today's Section Refactor

## Overview
Refactor the today's section in the home page to display practae models organized into three time-based sections: Current, Upcoming, and Past.

## Feature Requirements

### Sections
1. **Current**: Practae scheduled for today that are currently happening (time has passed)
2. **Upcoming**: Practae scheduled for today but haven't started yet (future time)
3. **Past**: Practae from previous days

### Filtering Logic
- Filter by date: Check if practae.date is today
- Filter by time: Compare practae.date time with current time
- Current: `practae.date.isToday && practae.date.isBefore(now)`
- Upcoming: `practae.date.isToday && practae.date.isAfter(now)`
- Past: `practae.date.isBefore(today)`

## Files to Create/Modify

### 1. Todays Bloc - State
**File**: `lib/features/home/blocs/todays_bloc/todays_state.dart`

Create the state class:

```dart
part of 'todays_bloc.dart';

class TodaysState extends Equatable {
  final List<PractaeModel> currentPractae;
  final List<PractaeModel> upcomingPractae;
  final List<PractaeModel> pastPractae;
  final CubitStatus status;
  
  const TodaysState({
    this.currentPractae = const [],
    this.upcomingPractae = const [],
    this.pastPractae = const [],
    this.status = CubitStatus.initial,
  });
  
  TodaysState copyWith({
    List<PractaeModel>? currentPractae,
    List<PractaeModel>? upcomingPractae,
    List<PractaeModel>? pastPractae,
    CubitStatus? status,
  }) {
    return TodaysState(
      currentPractae: currentPractae ?? this.currentPractae,
      upcomingPractae: upcomingPractae ?? this.upcomingPractae,
      pastPractae: pastPractae ?? this.pastPractae,
      status: status ?? this.status,
    );
  }
  
  @override
  List<Object?> get props => [currentPractae, upcomingPractae, pastPractae, status];
}
```

### 2. Todays Bloc - Logic
**File**: `lib/features/home/blocs/todays_bloc/todays_bloc.dart`

Create the bloc with filtering logic:

```dart
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/di.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/shared/data/repositories/practae_repository.dart';
import 'package:practae/shared/domain/models/practae_model.dart';
import 'package:practae/shared/domain/enums/practae_progress.dart';

part 'todays_state.dart';

class TodaysBloc extends Cubit<TodaysState> {
  TodaysBloc()
      : super(const TodaysState(
          currentPractae: [],
          upcomingPractae: [],
          pastPractae: [],
          status: CubitStatus.initial,
        ));

  final _repo = gi<PractaeRepository>();

  Future<void> loadTodaysSections() async {
    emit(state.copyWith(status: CubitStatus.loading));
    
    final allPractae = _repo.getAll();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    // Filter current practae (today's date, time has passed)
    final current = allPractae.where((p) {
      final practaeDate = DateTime(p.date.year, p.date.month, p.date.day);
      final isSameDay = practaeDate.isAtSameMomentAs(today);
      final hasStarted = p.date.isBefore(now);
      
      return isSameDay && hasStarted && 
             (p.progress == PractaeProgress.inProgress || 
              p.progress == PractaeProgress.notStarted);
    }).toList();
    
    // Filter upcoming practae (today's date, time hasn't passed)
    final upcoming = allPractae.where((p) {
      final practaeDate = DateTime(p.date.year, p.date.month, p.date.day);
      final isSameDay = practaeDate.isAtSameMomentAs(today);
      final notStarted = p.date.isAfter(now);
      
      return isSameDay && notStarted && 
             (p.progress == PractaeProgress.inProgress || 
              p.progress == PractaeProgress.notStarted);
    }).toList();
    
    // Filter past practae (before today)
    final past = allPractae.where((p) {
      final practaeDate = DateTime(p.date.year, p.date.month, p.date.day);
      return practaeDate.isBefore(today) && 
             (p.progress == PractaeProgress.inProgress || 
              p.progress == PractaeProgress.notStarted);
    }).toList();
    
    emit(state.copyWith(
      currentPractae: current,
      upcomingPractae: upcoming,
      pastPractae: past,
      status: CubitStatus.success,
    ));
  }
}
```

### 3. Home Page UI
**File**: `lib/features/home/home_page.dart` (or similar)

Create sections in the UI:

```dart
class _TodaysSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodaysBloc, TodaysState>(
      builder: (context, state) {
        if (state.status == CubitStatus.loading) {
          return Center(child: CircularProgressIndicator());
        }
        
        return Column(
          children: [
            // Current Section
            if (state.currentPractae.isNotEmpty) ...[
              _SectionHeader(title: 'Current'),
              SizedBox(height: 12),
              ...state.currentPractae.map((p) => _PractaeCard(practae: p)),
            ],
            
            // Upcoming Section
            if (state.upcomingPractae.isNotEmpty) ...[
              SizedBox(height: 24),
              _SectionHeader(title: 'Upcoming'),
              SizedBox(height: 12),
              ...state.upcomingPractae.map((p) => _PractaeCard(practae: p)),
            ],
            
            // Past Section
            if (state.pastPractae.isNotEmpty) ...[
              SizedBox(height: 24),
              _SectionHeader(title: 'Past'),
              SizedBox(height: 12),
              ...state.pastPractae.map((p) => _PractaeCard(practae: p)),
            ],
          ],
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  
  const _SectionHeader({required this.title});
  
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: AppFonts.bodySmall().copyWith(
            color: AppColors.dark200,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _PractaeCard extends StatelessWidget {
  final PractaeModel practae;
  
  const _PractaeCard({required this.practae});
  
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.dark200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(practae.title, style: AppFonts.bodySmall()),
          SizedBox(height: 8),
          Text(
            _formatTime(practae.date),
            style: AppFonts.caption().copyWith(color: AppColors.dark200),
          ),
        ],
      ),
    );
  }
  
  String _formatTime(DateTime date) {
    // Format time logic
    return '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
```

## Edge Cases & Considerations

1. **Empty States**: Show appropriate messages when sections are empty
2. **Time Comparison**: Use precise DateTime comparison to avoid timezone issues
3. **Sorting**: Sort practae by time within each section
4. **Performance**: Consider caching filtered lists if performance becomes an issue
5. **Real-time Updates**: Practae should move between sections as time passes
6. **Progress Filter**: Only show practae that are not completed

## Expected Behavior

1. On home page load, fetch all practae and categorize them
2. Display sections with headers
3. Each section shows relevant practae cards
4. Cards show title, time, and other relevant info
5. Sections dynamically update based on current time
