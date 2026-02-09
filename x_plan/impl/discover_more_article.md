# Implementation Plan: Discover More Article Screen

## Overview

When user clicks on a "Discover More" question in the ThreadScreen, navigate to a new screen that calls an AI service to generate a short markdown article. The article content appears with a ChatGPT-like fast typing animation (streaming text effect).

## User Flow

1. User is on ThreadScreen viewing a post
2. User taps on a "Discover More" question item
3. Navigate to DiscoverArticleScreen with the question and post context
4. Screen shows loading state briefly, then AI generates article
5. Article content types in character-by-character with fast animation
6. User can scroll and read the full article
7. User taps back to return to ThreadScreen

## Files to Create/Modify

### 1. NEW: `lib/shared/ai/services/discover_article_service.dart`
AI service for generating short articles based on discover more questions.

### 2. NEW: `lib/shared/ai/functions/generate_discover_article_function.dart`
Function declaration for the AI to return structured article content.

### 3. NEW: `assets/prompts/discover_article_system.txt`
System prompt for generating concise, engaging articles.

### 4. NEW: `lib/widgets/typewriter_text.dart`
Reusable typewriter animation widget for text (used across the app).

### 5. NEW: `lib/features/home/screens/discover_article_screen.dart`
New screen to display the streaming article content with typing animation.

### 6. NEW: `lib/features/home/blocs/discover_article_cubit/discover_article_cubit.dart`
State management for article generation (no typing logic - handled in UI).

### 7. NEW: `lib/routing/routes/discover_article_route.dart`
Route definition for the new screen.

### 8. MODIFY: `lib/routing/routes/route.dart`
Add import and route getter for DiscoverArticleRoute.

### 9. MODIFY: `lib/routing/app_routes.dart`
Add route to router.

### 10. MODIFY: `lib/features/home/screens/thread_screen.dart`
Add onTap to _DiscoverItem to navigate to new screen.

### 11. MODIFY: `lib/di.dart`
Register DiscoverArticleService in dependency injection.

---

## Phase 1: AI Service & Function Declaration

### 1.1 `lib/shared/ai/functions/generate_discover_article_function.dart`

```dart
import 'package:practae/shared/ai/base/base_function_call.dart';

class GenerateDiscoverArticleFunction extends BaseFunctionCall {
  @override
  String get name => 'generate_discover_article';

  @override
  String get description => 'Generate a short markdown article answering a curiosity question';

  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': {
      'title': {
        'type': 'string',
        'description': 'A concise, engaging title for the article (max 60 chars)',
      },
      'body': {
        'type': 'string',
        'description': 'Markdown body of the article (300-600 words). Use headers, bullet points, and emphasis for readability.',
      },
    },
    'required': ['title', 'body'],
  };

  @override
  bool get isClientSide => true; // UI handles the response

  @override
  Future<Map<String, dynamic>> handleCall(Map<String, dynamic> args) async {
    return args; // Pass through to UI
  }
}
```

### 1.2 `lib/shared/ai/services/discover_article_service.dart`

```dart
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/base/base_gemini_service.dart';
import 'package:practae/shared/ai/functions/generate_discover_article_function.dart';
import 'package:practae/shared/ai/models/ai_response.dart';
import 'package:practae/shared/utils/logg.dart';

const _log = AppLog('DiscoverArticleService');

class DiscoverArticleResult {
  final String title;
  final String body;
  
  DiscoverArticleResult({required this.title, required this.body});
}

class DiscoverArticleService extends BaseGeminiService {
  @override
  List<BaseFunctionCall> get functionDeclarations => [GenerateDiscoverArticleFunction()];

  Future<void> init() async {
    final systemPrompt = await rootBundle.loadString('assets/prompts/discover_article_system.txt');
    await initialize(
      systemPromptText: systemPrompt,
      onlyFunctionCalls: true,
    );
  }

  /// Generate article for a discover more question
  Future<DiscoverArticleResult> generateArticle({
    required String question,
    required String postTitle,
    required String postContext,
  }) async {
    clearHistory();
    
    final prompt = '''
Question to explore: $question

Context from the original post:
Title: $postTitle
Content: $postContext

Generate an engaging, informative article that answers this question.
''';

    _log.debug('generateArticle', 'Generating article for: $question');
    
    final completer = Completer<DiscoverArticleResult>();
    late StreamSubscription<GeminiResponse> subscription;
    
    subscription = responseStream.listen(
      (response) {
        if (response.functionCalls.isNotEmpty) {
          final call = response.functionCalls.first;
          if (call.name == 'generate_discover_article') {
            final title = call.args['title'] as String? ?? 'Untitled';
            final body = call.args['body'] as String? ?? '';
            completer.complete(DiscoverArticleResult(title: title, body: body));
            subscription.cancel();
          }
        }
      },
      onError: (error) {
        completer.completeError(error);
        subscription.cancel();
      },
    );

    await sendMessage(prompt);
    return completer.future;
  }
}
```

### 1.3 `assets/prompts/discover_article_system.txt`

```text
You are a knowledgeable writer creating short, engaging articles for curious learners.

Your task is to answer "Discover More" questions with concise, well-structured articles.

Guidelines:
- Keep articles between 300-600 words
- Use markdown formatting: headers (##, ###), bullet points, **bold**, *italics*
- Start with a hook that captures attention
- Break down complex topics into digestible sections
- Include practical examples or real-world applications
- End with a thought-provoking insight or takeaway
- Maintain an informative but conversational tone
- Stay focused on the specific question asked

Always use the generate_discover_article function to return your response.
```

---

## Phase 2: Reusable Typewriter Widget

### 2.1 `lib/widgets/typewriter_text.dart`

Reusable widget for typing animation effect - NO KaTeX, just plain text.

```dart
import 'package:flutter/material.dart';

/// Reusable typewriter text widget with fast typing animation.
/// Can be used across the app for ChatGPT-like text reveal effects.
class TypewriterText extends StatefulWidget {
  const TypewriterText({
    required this.text,
    required this.style,
    this.charsPerTick = 3,
    this.tickDuration = const Duration(milliseconds: 10),
    this.onComplete,
    super.key,
  });

  /// The full text to type out
  final String text;

  /// Text style to apply
  final TextStyle style;

  /// Number of characters to reveal per tick (default: 3 for fast typing)
  final int charsPerTick;

  /// Duration between ticks (default: 10ms for fast typing)
  final Duration tickDuration;

  /// Callback when typing animation completes
  final VoidCallback? onComplete;

  @override
  State<TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<TypewriterText> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<int> _charCount;
  
  @override
  void initState() {
    super.initState();
    _initAnimation();
  }

  @override
  void didUpdateWidget(TypewriterText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _controller.dispose();
      _initAnimation();
    }
  }

  void _initAnimation() {
    final totalChars = widget.text.length;
    final totalDuration = Duration(
      milliseconds: (totalChars / widget.charsPerTick).ceil() * widget.tickDuration.inMilliseconds,
    );

    _controller = AnimationController(duration: totalDuration, vsync: this);

    _charCount = IntTween(begin: 0, end: totalChars).animate(_controller)
      ..addListener(() => setState(() {}))
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onComplete?.call();
        }
      });

    _controller.forward();
  }

  /// Skip animation and show full text immediately
  void skipToEnd() {
    _controller.value = 1.0;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayedText = widget.text.substring(0, _charCount.value);
    return Text(displayedText, style: widget.style);
  }
}

/// Blinking cursor widget for typewriter effect
class TypewriterCursor extends StatefulWidget {
  const TypewriterCursor({
    this.color,
    this.width = 8,
    this.height = 20,
    super.key,
  });

  final Color? color;
  final double width;
  final double height;

  @override
  State<TypewriterCursor> createState() => _TypewriterCursorState();
}

class _TypewriterCursorState extends State<TypewriterCursor> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _controller.value,
          child: Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: widget.color ?? Theme.of(context).primaryColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      },
    );
  }
}
```

---

## Phase 3: State Management (Cubit)

### 3.1 `lib/features/home/blocs/discover_article_cubit/discover_article_cubit.dart`

Cubit handles AI generation only - typing animation is handled by the UI widget.

```dart
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:practae/shared/ai/services/discover_article_service.dart';

part 'discover_article_state.dart';

class DiscoverArticleCubit extends Cubit<DiscoverArticleState> {
  final DiscoverArticleService _service;
  
  DiscoverArticleCubit({required DiscoverArticleService service})
      : _service = service,
        super(const DiscoverArticleState());

  Future<void> generateArticle({
    required String question,
    required String postTitle,
    required String postContext,
  }) async {
    emit(state.copyWith(
      status: DiscoverArticleStatus.loading,
      question: question,
      postTitle: postTitle,
      postContext: postContext,
    ));

    try {
      await _service.init();
      final result = await _service.generateArticle(
        question: question,
        postTitle: postTitle,
        postContext: postContext,
      );

      emit(state.copyWith(
        status: DiscoverArticleStatus.loaded,
        title: result.title,
        body: result.body,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: DiscoverArticleStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  /// Called when typing animation completes
  void onTypingComplete() {
    emit(state.copyWith(status: DiscoverArticleStatus.complete));
  }

  /// Retry generation with stored context
  void retry() {
    if (state.question.isNotEmpty) {
      generateArticle(
        question: state.question,
        postTitle: state.postTitle,
        postContext: state.postContext,
      );
    }
  }
}
```

### 3.2 `lib/features/home/blocs/discover_article_cubit/discover_article_state.dart`

```dart
part of 'discover_article_cubit.dart';

enum DiscoverArticleStatus { initial, loading, loaded, complete, error }

class DiscoverArticleState extends Equatable {
  final DiscoverArticleStatus status;
  final String question;
  final String postTitle;
  final String postContext;
  final String title;
  final String body;
  final String? errorMessage;

  const DiscoverArticleState({
    this.status = DiscoverArticleStatus.initial,
    this.question = '',
    this.postTitle = '',
    this.postContext = '',
    this.title = '',
    this.body = '',
    this.errorMessage,
  });

  bool get isTyping => status == DiscoverArticleStatus.loaded;
  bool get isComplete => status == DiscoverArticleStatus.complete;

  DiscoverArticleState copyWith({
    DiscoverArticleStatus? status,
    String? question,
    String? postTitle,
    String? postContext,
    String? title,
    String? body,
    String? errorMessage,
  }) {
    return DiscoverArticleState(
      status: status ?? this.status,
      question: question ?? this.question,
      postTitle: postTitle ?? this.postTitle,
      postContext: postContext ?? this.postContext,
      title: title ?? this.title,
      body: body ?? this.body,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, question, postTitle, postContext, title, body, errorMessage];
}
```

---

## Phase 4: Screen UI

All UI should use proper widget classes - NO functional widgets like `_buildBody()`.

### 4.1 `lib/features/home/screens/discover_article_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:practae/di.dart';
import 'package:practae/features/home/blocs/discover_article_cubit/discover_article_cubit.dart';
import 'package:practae/shared/ai/services/discover_article_service.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/constants.dart';
import 'package:practae/widgets/typewriter_text.dart';

class DiscoverArticleScreen extends StatelessWidget {
  final String question;
  final String postTitle;
  final String postContext;

  const DiscoverArticleScreen({
    super.key,
    required this.question,
    required this.postTitle,
    required this.postContext,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DiscoverArticleCubit(service: gi<DiscoverArticleService>())
        ..generateArticle(
          question: question,
          postTitle: postTitle,
          postContext: postContext,
        ),
      child: const _DiscoverArticleScaffold(),
    );
  }
}

/// Main scaffold with app bar and body - uses widget composition, not functional widgets
class _DiscoverArticleScaffold extends StatelessWidget {
  const _DiscoverArticleScaffold();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const _DiscoverArticleAppBar(),
      body: const _DiscoverArticleBody(),
    );
  }
}

/// App bar widget
class _DiscoverArticleAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _DiscoverArticleAppBar();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DiscoverArticleCubit, DiscoverArticleState>(
      builder: (context, state) {
        return AppBar(
          backgroundColor: AppColors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.darkGray6),
            onPressed: () => context.pop(),
          ),
          title: Text(
            'Discover More',
            style: AppFonts.titleMedium(color: AppColors.darkGray6),
          ),
          centerTitle: true,
          actions: [
            if (state.isTyping)
              TextButton(
                onPressed: () => context.read<DiscoverArticleCubit>().onTypingComplete(),
                child: Text('Skip', style: AppFonts.bodySmall(color: AppColors.coral)),
              ),
          ],
        );
      },
    );
  }
}

/// Body widget that switches between loading, error, and article views
class _DiscoverArticleBody extends StatelessWidget {
  const _DiscoverArticleBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DiscoverArticleCubit, DiscoverArticleState>(
      builder: (context, state) {
        return switch (state.status) {
          DiscoverArticleStatus.initial || DiscoverArticleStatus.loading => 
            _LoadingView(question: state.question),
          DiscoverArticleStatus.error => 
            _ErrorView(message: state.errorMessage ?? 'Failed to generate article'),
          DiscoverArticleStatus.loaded || DiscoverArticleStatus.complete => 
            _ArticleContentView(state: state),
        };
      },
    );
  }
}

/// Loading state view
class _LoadingView extends StatelessWidget {
  final String question;
  
  const _LoadingView({required this.question});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: AppColors.coral),
            const SizedBox(height: 24),
            Text(
              'Exploring...',
              style: AppFonts.titleMedium(color: AppColors.darkGray6),
            ),
            const SizedBox(height: 12),
            Text(
              question,
              style: AppFonts.bodyMedium(color: AppColors.darkGray7),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Error state view
class _ErrorView extends StatelessWidget {
  final String message;

  const _ErrorView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: 64, color: AppColors.darkGray7),
            const SizedBox(height: 16),
            Text(
              message,
              style: AppFonts.bodyMedium(color: AppColors.darkGray7),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            TextButton(
              onPressed: () => context.read<DiscoverArticleCubit>().retry(),
              child: Text('Try Again', style: AppFonts.bodyMedium(color: AppColors.coral)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Article content view with typewriter animation
class _ArticleContentView extends StatelessWidget {
  final DiscoverArticleState state;

  const _ArticleContentView({required this.state});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ArticleHeader(title: state.title),
          const SizedBox(height: 24),
          _ArticleBody(body: state.body, isTyping: state.isTyping),
          if (state.isTyping)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: TypewriterCursor(color: AppColors.coral),
            ),
          if (state.isComplete)
            const _ArticleEndIndicator(),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

/// Article header with title and accent bar
class _ArticleHeader extends StatelessWidget {
  final String title;

  const _ArticleHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppFonts.titleLarge(color: AppColors.darkGray6)),
        const SizedBox(height: 8),
        Container(
          height: 4,
          width: 60,
          decoration: BoxDecoration(
            color: AppColors.coral,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }
}

/// Article body with typewriter text animation or markdown
class _ArticleBody extends StatelessWidget {
  final String body;
  final bool isTyping;

  const _ArticleBody({required this.body, required this.isTyping});

  @override
  Widget build(BuildContext context) {
    if (isTyping) {
      // Use TypewriterText for typing animation
      return TypewriterText(
        text: body,
        style: AppFonts.bodyLarge(color: AppColors.darkGray7, fontWeight: regular).copyWith(height: 1.7),
        onComplete: () => context.read<DiscoverArticleCubit>().onTypingComplete(),
      );
    }

    // Show full markdown when complete
    return MarkdownBlock(
      data: body,
      selectable: true,
      config: MarkdownConfig(
        configs: [
          H1Config(style: AppFonts.titleLarge(color: AppColors.darkGray6, fontWeight: bold)),
          H2Config(style: AppFonts.titleMedium(color: AppColors.darkGray6, fontWeight: bold).copyWith(fontSize: 20)),
          H3Config(style: AppFonts.titleMedium(color: AppColors.darkGray6, fontWeight: semiBold)),
          PConfig(textStyle: AppFonts.bodyLarge(color: AppColors.darkGray7, fontWeight: regular).copyWith(height: 1.7)),
          BlockquoteConfig(textColor: AppColors.darkGray7, sideColor: AppColors.coral),
          HrConfig(color: AppColors.gray100, height: 1),
        ],
      ),
    );
  }
}

/// End of article indicator
class _ArticleEndIndicator extends StatelessWidget {
  const _ArticleEndIndicator();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.check_circle_outline_rounded,
              size: 48,
              color: AppColors.coral.withOpacity(0.5),
            ),
            const SizedBox(height: 8),
            Text(
              'End of article',
              style: AppFonts.bodySmall(color: AppColors.darkGray7),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## Phase 5: Routing

### 5.1 `lib/routing/routes/discover_article_route.dart`

```dart
part of 'route.dart';

class DiscoverArticleData {
  final String question;
  final String postTitle;
  final String postContext;

  DiscoverArticleData({
    required this.question,
    required this.postTitle,
    required this.postContext,
  });
}

class DiscoverArticleRoute extends AppRoute {
  const DiscoverArticleRoute() : super('/discover-article', name: 'DiscoverArticle');

  @override
  Page<dynamic> pageBuilder(BuildContext context, GoRouterState state) {
    final data = state.extra as DiscoverArticleData;
    return buildPageWithAnimation(
      context: context,
      state: state,
      child: DiscoverArticleScreen(
        question: data.question,
        postTitle: data.postTitle,
        postContext: data.postContext,
      ),
    );
  }
}
```

### 5.2 MODIFY: `lib/routing/routes/route.dart`

Add to imports:
```dart
import 'package:practae/features/home/screens/discover_article_screen.dart';
```

Add to part declarations:
```dart
part 'discover_article_route.dart';
```

Add to AppRoute class:
```dart
static DiscoverArticleRoute get discoverArticle => const DiscoverArticleRoute();
```

### 5.3 MODIFY: `lib/routing/app_routes.dart`

Add to routes list:
```dart
AppRoute.discoverArticle.toGoRoute(),
```

---

## Phase 6: Wire Up Navigation & DI

### 6.1 MODIFY: `lib/di.dart`

Add registration:
```dart
import 'package:practae/shared/ai/services/discover_article_service.dart';

// In registerDependencies():
gi.registerLazySingleton<DiscoverArticleService>(() => DiscoverArticleService());
```

### 6.2 MODIFY: `lib/features/home/screens/thread_screen.dart`

Update _DiscoverItem to include onTap navigation:

```dart
// In _buildDiscoverMoreSection(), update the map:
...widget.post.discoverMoreQuestions.map(
  (question) => Column(
    children: [
      _DiscoverItem(
        title: question,
        onTap: () => _navigateToDiscoverArticle(question),
      ),
      const Divider(height: 1, color: AppColors.lightGrey2),
    ],
  ),
),

// Add method to _ThreadScreenState:
void _navigateToDiscoverArticle(String question) {
  final postContext = widget.post.contents.map((c) => c.text).join('\n\n');
  context.push(
    AppRoute.discoverArticle.route(),
    extra: DiscoverArticleData(
      question: question,
      postTitle: widget.post.title,
      postContext: postContext,
    ),
  );
}

// Update _DiscoverItem widget:
class _DiscoverItem extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _DiscoverItem({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(title, style: AppFonts.bodySmall(color: AppColors.text01))),
            Icon(Icons.chevron_right, color: AppColors.text02, size: 18),
          ],
        ),
      ),
    );
  }
}
```

---

## Files Summary

| File | Action |
|------|--------|
| `lib/shared/ai/functions/generate_discover_article_function.dart` | CREATE |
| `lib/shared/ai/services/discover_article_service.dart` | CREATE |
| `assets/prompts/discover_article_system.txt` | CREATE |
| `lib/widgets/typewriter_text.dart` | CREATE (reusable across app) |
| `lib/features/home/blocs/discover_article_cubit/discover_article_cubit.dart` | CREATE |
| `lib/features/home/blocs/discover_article_cubit/discover_article_state.dart` | CREATE (part file) |
| `lib/features/home/screens/discover_article_screen.dart` | CREATE |
| `lib/routing/routes/discover_article_route.dart` | CREATE |
| `lib/routing/routes/route.dart` | MODIFY (add import, part, getter) |
| `lib/routing/app_routes.dart` | MODIFY (add route) |
| `lib/features/home/screens/thread_screen.dart` | MODIFY (add onTap navigation) |
| `lib/di.dart` | MODIFY (register service) |

---

## Testing Checklist

- [ ] Tapping a discover more question navigates to DiscoverArticleScreen
- [ ] Loading state shows question context
- [ ] Article generates successfully via AI
- [ ] TypewriterText animation displays with fast typing effect (~300 chars/second)
- [ ] Skip button stops animation and shows full markdown content
- [ ] Error state shows with retry option
- [ ] Back navigation returns to ThreadScreen
- [ ] Markdown renders correctly when typing completes (headers, bullets, emphasis)
- [ ] TypewriterCursor blinks during typing animation
- [ ] "End of article" indicator shows when complete
- [ ] TypewriterText widget can be reused in other screens
