# Refined Plan: Today/Feeds Section

## User Instructions
Plan the today/feeds section of the app.

## Context
- `FeedsScreen` is the main container using `CustomScrollView` with slivers, displaying a "Today" header and `TodaySection`
- `TodaySection` is a `StatefulWidget` using `BlocBuilder<TodaysBloc, TodaysState>` to render practae cards
- `TodaysBloc` manages state with `currentPractae` (started/past) and `upcomingPractae` (future) lists
- `_PractaeCard` widget displays practae info: plan title, practae title, duration, time, and "toLearn" preview
- Data flow: `TodaysBloc` → `PractaeRepository` → `PractaeGenerationService` for pre-generated content
- Uses `AppFonts`, `AppColors` from shared/utils for consistent styling
- Navigation via `go_router` to `AppRoute.practaeContent` on card tap

## Plan
The Today/Feeds section currently shows a simple vertical list of practae cards split into "Current" and "Upcoming" sections. The core architecture is solid—`TodaysBloc` handles the data loading and filtering logic while `TodaySection` renders the UI using `BlocBuilder`.

**Current Implementation Review:**
- Cards display: plan title (small), practae title (medium), duration chip, time, and "toLearn" text
- Empty state shows "No practae scheduled" message
- FAB at bottom-right creates new chat/plan
- Debug button (bottom-left) for database viewer

**Potential Enhancements to Discuss:**
1. **Visual hierarchy** - The "Current" section could be more prominent since it represents what the user should focus on now
2. **Progress indicators** - Show completion state on cards (the circular placeholder on the right is empty)
3. **Time-based grouping** - Consider grouping upcoming by day instead of a flat list
4. **Pull-to-refresh** - Add refresh capability to reload practae
5. **Card interactions** - Swipe actions for quick complete/reschedule
6. **Empty state** - More actionable empty state prompting user to create their first plan
7. **Section transitions** - Animate cards moving from "Upcoming" to "Current" as time passes

## Notes
- `TodaysBloc.loadTodaysSections()` calls `_generationService.ensureAllPlansHaveUpcomingPractae()` which may trigger AI content generation
- The bloc has `completePractae()` and `startPractae()` methods but these aren't exposed in the current UI
- `_PractaeCard` already differentiates between current (shows duration chip + toLearn preview) and upcoming (simpler display)
- Consider whether "feeds" should include more than just practae (e.g., completed items, achievements, tips)
