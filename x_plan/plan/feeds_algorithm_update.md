# Refined Plan: Feeds Algorithm Update

## User Instructions
Update the feeds algorithm with several enhancements: random past timestamps for posts, 12 unread posts per agent bank, post scoring system, smart feed selection (2 highest score + 2 random per agent), stream controller for loading state exposure, and delayed disappearance for checked items.

## Context
- `FeedGenerationService` in [feed_generation_service.dart](lib/shared/services/feed_generation_service.dart) handles post generation with `ensureFeedHasEnoughPosts()` and `_generatePostsForAgent()`
- `PostModel` in [post_model.dart](lib/shared/domain/models/post_model.dart) has `date`, `viewed`, `impressions` fields - needs new `score` field
- `PostRepository` in [post_repository.dart](lib/shared/data/repositories/post_repository.dart) provides `getFeedPosts()` with shuffle randomization
- `FeedsBloc` in [feeds_bloc.dart](lib/features/home/blocs/feeds_bloc/feeds_bloc.dart) manages feed state and calls generation service
- `FeedsScreen` uses `BlocBuilder` to listen to `FeedsBloc` state for loading/success/error
- Posts currently use `DateTime.now()` for the date field
- Current constants: `minActivePosts = 10`, `maxPerAgent = 10`

## Plan

**1. Post Scoring System**
Add a `score` field to `PostModel` (double, default 0.0). The score will be used for feed prioritization - posts with higher engagement or freshness get higher scores. Update `PostLocalEntity` to persist the score. The scoring algorithm can consider factors like recency, content type, or agent priority. Initially, assign random scores (0.0-1.0) at generation time, allowing future enhancement with real engagement metrics.

**2. Random Past Timestamp Generation**
When creating posts in `_generatePostsForAgent()`, instead of `DateTime.now()`, generate a random time earlier today. Create a utility function that produces a `DateTime` between midnight today and the current moment. This gives the feed a more organic, "posted throughout the day" feel.

**3. Agent Bank Post Count (12 Unread Per Agent)**
Update `FeedGenerationService` constants to maintain 12 unread posts per agent bank. Change `maxPerAgent` from 10 to 12. The service should track unread posts per agent rather than just total active posts - ensure each agent has 12 posts where `viewed == false`. Modify `ensureFeedHasEnoughPosts()` to check per-agent unread counts and generate only for agents below threshold.

**4. Smart Feed Selection Algorithm**
Replace the simple shuffle in `PostRepository.getFeedPosts()` with a smarter selection:
- Group posts by agent
- From each agent's pool, select 4 posts: 2 with highest scores + 2 random
- Combine all selected posts into a single list
- Shuffle the combined list for final feed order
This ensures balanced representation across agents while surfacing high-quality content.

**5. Stream Controller for Loading State**
Add a `StreamController<bool>` (or a loading state enum) to `FeedGenerationService` that broadcasts when generation starts/completes. Expose this as a public stream getter `Stream<bool> get isGenerating`. Any screen (like `FeedsScreen`) can subscribe to this stream to show loading indicators during background generation. The bloc can also relay this state for reactive UI updates.

**6. Delayed Disappearance for Checked Items**
Currently posts with `viewed=true && impressions >= 2` are filtered out immediately via `shouldShowInFeed`. Modify this behavior: instead of instant removal, keep checked items visible in the current session's feed list. They should only disappear on the next feed refresh/reload. Implement by:
- Adding a `markedForRemoval` transient flag or tracking removed IDs in the bloc state
- Filtering happens in `refreshFeed()` rather than in realtime state updates
- Update `markPostViewed()` in `FeedsBloc` to NOT remove the post from the current `posts` list

## Notes
- `PostLocalEntity` needs schema update for `score` field - ensure migration handles existing posts (default score = 0.5)
- Stream controller must be properly disposed in `FeedGenerationService` if service is ever disposed
- Per-agent unread tracking requires new query: `getUnreadCountForAgent(String agentId)`
- Consider debouncing the loading stream to avoid UI flicker on quick operations
- The 4-per-agent selection (2 high score + 2 random) only applies when agent has >= 4 unread posts; fewer posts means take all available
