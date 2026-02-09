import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:practae/constants/assets.dart';
import 'package:practae/di.dart';
import 'package:practae/features/home/blocs/discover_more/discover_article_cubit.dart';
import 'package:practae/shared/ai/services/discover_article_service.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/constants.dart';
import 'package:practae/widgets/typewriter_text.dart';

class DiscoverArticleScreen extends StatelessWidget {
  final String question;
  final String postTitle;
  final String postContext;
  final String agentName;

  const DiscoverArticleScreen({
    super.key,
    required this.question,
    required this.postTitle,
    required this.postContext,
    required this.agentName,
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
      child: _DiscoverArticleScaffold(
        question: question,
        agentName: agentName,
      ),
    );
  }
}

/// Main scaffold with custom header and body
class _DiscoverArticleScaffold extends StatelessWidget {
  final String question;
  final String agentName;

  const _DiscoverArticleScaffold({
    required this.question,
    required this.agentName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            _DiscoverArticleHeader(
              question: question,
              agentName: agentName,
            ),
            const Expanded(child: _DiscoverArticleBody()),
          ],
        ),
      ),
    );
  }
}

/// Custom header widget matching the app style
class _DiscoverArticleHeader extends StatelessWidget {
  final String question;
  final String agentName;

  const _DiscoverArticleHeader({
    required this.question,
    required this.agentName,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DiscoverArticleCubit, DiscoverArticleState>(
      builder: (context, state) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            border: Border(
              bottom: BorderSide(color: AppColors.lightGrey2, width: 1),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row with back button and skip/filter
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 19, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.lightGrey7,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: SvgPicture.asset(
                            AppAssets.caretLeft,
                            width: 16,
                            height: 16,
                            colorFilter: ColorFilter.mode(AppColors.darkGray6, BlendMode.srcIn),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (state.isTyping)
                      GestureDetector(
                        onTap: () => context.read<DiscoverArticleCubit>().onTypingComplete(),
                        child: Text(
                          'Skip',
                          style: AppFonts.bodySmall(color: AppColors.coral),
                        ),
                      )
                    else
                      SvgPicture.asset(
                        AppAssets.circleFilter,
                        width: 24,
                        height: 24,
                        colorFilter: ColorFilter.mode(AppColors.darkGray6, BlendMode.srcIn),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  state.title.isNotEmpty ? state.title : question,
                  style: AppFonts.titleMedium(color: AppColors.darkGray6, fontWeight: bold),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 12),
              // Agent tag
              Padding(
                padding: const EdgeInsets.only(left: 24, right: 24, bottom: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.lightGrey7,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.lightGrey2),
                  ),
                  child: Text(
                    agentName,
                    style: AppFonts.bodyXS(color: AppColors.darkGray6, fontWeight: medium),
                  ),
                ),
              ),
            ],
          ),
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
          DiscoverArticleStatus.initial || DiscoverArticleStatus.loading => _LoadingView(
              question: state.question,
            ),
          DiscoverArticleStatus.error => _ErrorView(
              message: state.errorMessage ?? 'Failed to generate article',
            ),
          DiscoverArticleStatus.loaded || DiscoverArticleStatus.complete => _ArticleContentView(
              state: state,
            ),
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
class _ArticleContentView extends StatefulWidget {
  final DiscoverArticleState state;

  const _ArticleContentView({required this.state});

  @override
  State<_ArticleContentView> createState() => _ArticleContentViewState();
}

class _ArticleContentViewState extends State<_ArticleContentView> {
  final GlobalKey<TypewriterTextState> _typewriterKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ArticleBody(
            body: widget.state.body,
            isTyping: widget.state.isTyping,
            typewriterKey: _typewriterKey,
          ),
          if (widget.state.isTyping)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: TypewriterCursor(color: AppColors.coral),
            ),
          if (widget.state.isComplete) const _ArticleEndIndicator(),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

/// Article body with typewriter text animation or markdown
class _ArticleBody extends StatelessWidget {
  final String body;
  final bool isTyping;
  final GlobalKey<TypewriterTextState>? typewriterKey;

  const _ArticleBody({
    required this.body,
    required this.isTyping,
    this.typewriterKey,
  });

  @override
  Widget build(BuildContext context) {
    if (isTyping) {
      // Use TypewriterText for typing animation
      return TypewriterText(
        key: typewriterKey,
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
          H2Config(
            style: AppFonts.titleMedium(color: AppColors.darkGray6, fontWeight: bold).copyWith(fontSize: 20),
          ),
          H3Config(style: AppFonts.titleMedium(color: AppColors.darkGray6, fontWeight: semiBold)),
          PConfig(
            textStyle: AppFonts.bodyLarge(color: AppColors.darkGray7, fontWeight: regular).copyWith(height: 1.7),
          ),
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
              color: AppColors.coral.withValues(alpha: 0.5),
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
