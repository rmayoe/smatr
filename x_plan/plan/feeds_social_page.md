# Refined Plan: Social Feed Page (Agents → Posts)

## User Instructions
Transform the feeds page into a social media-style feed (like Twitter/Threads) where agents generate posts independently. Implement a new content generation algorithm where:
- Agents generate posts independently (not schedule-based)
- User retrieves posts, **randomizes them** (NOT sorted by date), and displays on feeds page
- Posts can be threads (longer content broken into multiple posts)
- Each post has `viewed` and `impressions` fields
- Posts with `viewed=true` AND `impressions >= 2` should NOT be displayed in feed

## Context
- **Current**: `FeedsScreen` shows schedule-based "Today" view with `currentPractae` and `upcomingPractae` sections
- **Existing Components**: `TodaysBloc`, `TodaySection`, `_PractaeCard` widget with plan title, practae title, duration, time
- **Demo Reference**: `demo_new_home.dart` has `_PostCard` widget with social media styling (avatar, content, like/comment/bookmark actions)
- **Icons Available**: `AppImages` has `like`, `comments`, `bookmark`, `stats` icons ready to use
- **Navigation**: Uses `go_router` and `AppRoute` for routing
- **State Management**: `flutter_bloc` pattern with repositories
- **Model**: `PractaeModel` (to be renamed `PostModel`) has `id`, `title`, `toLearn`, `content`, `date`, `duration`, `agentTitle`

## Plan

Transform the feeds page from a scheduled task list into a social media feed where agents post content. Remove time-based filtering ("Current"/"Upcoming") and replace with a unified **randomized** feed showing posts from all active agents. **Posts are shuffled, NOT sorted by date.**

### Core Architecture Updates

**PostGenerationService** (update `PractaeGenerationService`):
- **Bulk Generation Strategy**: Generate all content at once using Gemini function calls
- **Distribution Logic**:
  - Max 25 posts per agent
  - If user has N agents: distribute 70 posts total among them
  - Formula: `postsPerAgent = min(25, floor(70 / N))`
  - Examples: 10 agents = 7 each, 3 agents = 23 each, 1 agent = 25
- Single Gemini call returns list of content (up to 25 items per agent)
- Support thread creation for longer content (split into multiple posts)
- Posts are created with `viewed=false`, `impressions=0`
- Generation triggered: on app start, when post inventory is low, or manually
- Methods: `generateAllPosts()`, `generatePostsForAgents(List<AgentModel>)`

**FeedsBloc** (new, replaces `TodaysBloc`):
- Load posts from all active agents
- Filter: exclude posts where `viewed=true AND impressions >= 2`
- **Randomize post order using shuffle** (NOT sorted by date)
- Track post impressions when shown in feed
- Support pull-to-refresh (re-randomizes on refresh) and pagination
- Methods: `loadFeed()`, `refreshFeed()`, `loadMorePosts()`, `markPostViewed(postId)`, `incrementPostImpression(postId)`

**PostModel** (rename from `PractaeModel`):
- Keep: `id`, `title`, `content`, `date`, `agentId`, `agentTitle`
- Add: `viewed` (bool) - has user opened/viewed this post
- Add: `impressions` (int) - number of times shown in feed
- Add: `threadId` (string?) - groups multiple posts into a thread
- Add: `threadIndex` (int?) - position in thread (0, 1, 2...)
- Add: `threadTotal` (int?) - total posts in thread
- Remove schedule-related fields: `progress`, time-based filtering logic

**PostRepository** (update `PractaeRepository`):
- Fetch posts from all active agents without time filtering
- Filter out posts where `viewed=true AND impressions >= 2`
- Track engagement metrics (views, impressions)
- Support feed pagination
- Methods: `getUnviewedPosts()`, `markAsViewed(postId)`, `incrementImpressions(postId)`

### Visual Design - Social Feed Style

**PostCard** (replace `_PractaeCard`):
Following the `demo_new_home.dart` design pattern with horizontal layout:
- **Left**: Agent avatar (37x37, rounded 12px, gray placeholder)
- **Right Column**:
  - **Header Row**: Agent name (bold) + posted time ("2h ago")
  - **Content**: Post title (medium bold) + preview text (3 lines max, gray)
  - **Footer Row**: Thread indicator if part of thread (e.g., "1/3" chip)
- White background, 16px padding, minimal border, rounded corners
- Tap card → increment impressions, mark as viewed, navigate to `PostContentScreen`
- **Important**: Increment impression count each time card is shown in feed

**Feed Layout**:
- Remove "Current"/"Upcoming" section headers
- Remove schedule-based time badges
- **Randomized post order** - shuffle posts on each load/refresh (NOT sorted by date)
- Hide posts where `viewed=true AND impressions >= 2`
- Unified vertical list with consistent spacing
- Pull-to-refresh at top (re-randomizes posts)
- Load more indicator at bottom when scrolling
- Increment impression count when post enters viewport

### Screen Updates

**FeedsScreen**:
- Header: "Feed" title (left) + filter icon (right) for future filtering
- Remove FAB (per refactor plan — agent creation only in Agents tab)
- Remove debug button or move to settings
- Body: `BlocBuilder<FeedsBloc, FeedsState>` rendering `PostCard` list
- Add `RefreshIndicator` for pull-to-refresh

**Empty State**:
Change from "No practae scheduled" to social feed empty state:
- Icon: stacked papers/feed icon
- Title: "Your feed is empty"
- Subtitle: "Create an agent to start seeing posts"
- Action button: Navigate to Agents tab

### Interaction Enhancements

**View Tracking**:
- When post card tapped → set `viewed=true`
- When post shown in feed → increment `impressions` count
- Posts with `viewed=true AND impressions >= 2` are filtered out from future feeds
- This ensures users see fresh content and already-viewed posts don't dominate feed

**Thread Support**:
- Posts with same `threadId` are part of a thread
- Display thread indicator on card (e.g., "2/5")
- In post detail view, show navigation to other thread posts
- Threads allow breaking long content into digestible parts

**Impression Tracking**:
- Increment when post card is rendered in viewport
- Use intersection observer or scroll listener
- Store locally, sync with repository
- Maximum 2 impressions per post before hiding (if viewed)

### Filter/Sort Options (Future)

Prepare structure for future filtering:
- All posts (default, **randomized** - NOT sorted by date)
- Specific agent (still randomized)
- Thread view (group by thread)
- Unviewed only
- Sort options (future): random (default), newest, by agent

### Technical Notes

**Bloc State**:
```dart
class FeedsState {
  final List<PostModel> posts; // Already randomized and filtered
  final FeedsStatus status; // initial, loading, success, error
  final bool hasMore; // for pagination
  final String? errorMessage;
}
```

**Feed Filtering Logic**:
Posts are included in feed if:
- Agent is active (not retired)
- Post is NOT (`viewed=true AND impressions >= 2`)
- In other words: show if `viewed=false OR impressions < 2`

**Engagement Actions**:
- Store views/impressions locally in Hive
- Update counts in repository
- Views and impressions determine post visibility

**Performance**:
- Use `ListView.builder` with lazy loading
- Implement pagination (load 20 posts at a time)
- **Randomize using shuffle on load**, keep order stable during session until refresh
- Efficient impression tracking (debounce scroll events)
- Re-randomize on pull-to-refresh

### Files to Create/Update

**Create**:
- `lib/features/home/blocs/feeds_bloc/feeds_bloc.dart`
- `lib/features/home/blocs/feeds_bloc/feeds_state.dart`
- `lib/features/home/widgets/post_card.dart`
- `lib/features/home/widgets/thread_indicator.dart`

**Update**:
- `feeds_screen.dart`: Replace `TodaysBloc` with `FeedsBloc`, update UI
- `today_section.dart` → `feed_section.dart`: Transform to social feed list with randomization
- `post_model.dart` (renamed from `practae_model.dart`): Add `viewed`, `impressions`, thread fields
- `post_repository.dart` (renamed from `practae_repository.dart`): Add filtering and tracking methods
- `post_generation_service.dart` (renamed from `practae_generation_service.dart`): Update to generate posts independently with thread support

**Remove/Archive**:
- Schedule-based filtering logic in `TodaysBloc`
- Time-based section headers ("Current"/"Upcoming")
- Duration/time display on cards
- Like/comment/bookmark UI (for now, focus on view/impression tracking)

## Notes

- **Migration**: Existing practae data needs new fields added (default: `viewed: false`, `impressions: 0`, `threadId: null`)
- **Agent Avatar**: Currently placeholder; prepare for future agent profile images
- **Threads**: Multiple posts can share a `threadId` to form a thread; display in sequence
- **Impression Logic**: Post shown in viewport = increment impression; if `viewed=true AND impressions >= 2`, hide from feed
- **Randomization**: **Shuffle posts on each load/refresh using shuffle algorithm** - NOT sorted by date; keep order stable during session until refresh
- **View vs Impression**: `viewed` = user opened post detail; `impressions` = shown in feed scroll
- **Consistency**: Use same card design patterns as `demo_new_home.dart` for visual coherence
- **Storage**: Add fields to `PractaeLocalEntity` for views/impressions/thread data
- **Pull-to-Refresh**: Standard Flutter `RefreshIndicator` with coral accent color
- **Empty State**: Guide users to create agents, making the feed value proposition clear
- **Agent Content**: Each agent generates posts independently based on their `preferredContent` and `personalization`
- **Post Lifecycle**: Generated → Shown (impressions++) → Viewed → Hidden (if impressions >= 2)

## Content Generation Algorithm

**Bulk Generation via Gemini:**
1. Get list of all active agents
2. Calculate posts per agent: `postsPerAgent = min(25, floor(70 / agentCount))`
3. For each agent, call Gemini function with:
   - Agent's `preferredContent` list
   - Agent's `personalization` data (level, goal, style, tone, post length)
   - Number of posts to generate (`postsPerAgent`)
4. Gemini returns array of post content (title, body, duration, etc.)
5. Create `PractaeModel` objects with `viewed=false`, `impressions=0`
6. Store all posts in repository

**Distribution Examples:**
- 1 agent: 25 posts each = 25 total
- 2 agents: 25 posts each = 50 total
- 3 agents: 23 posts each = 69 total
- 5 agents: 14 posts each = 70 total
- 10 agents: 7 posts each = 70 total
- 20 agents: 3 posts each = 60 total

**Generation Timing:**
- On app startup (if post inventory is low)
- When total unviewed posts < 10 across all agents
- Manual trigger from settings/debug menu
- After creating new agent (regenerate for all agents)

**Thread Handling:**
- If post length preference is "5min", generate as thread (3-5 posts)
- Assign same `threadId` to related posts
- Set `threadIndex` and `threadTotal` appropriately
- Each thread post counts toward agent's post quota
