import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/features/agent/blocs/agent_bloc.dart';
import 'package:practae/features/home/blocs/feeds_bloc/feeds_bloc.dart';
import 'package:practae/features/home/blocs/post_interaction_cubit/post_interaction_cubit.dart';
import 'package:practae/features/home/widgets/comment_sheet.dart';
import 'package:practae/features/home/widgets/post_card.dart';
import 'package:practae/routing/routes/route.dart';
import 'package:practae/shared/domain/models/post_model.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/app_images.dart';
import 'package:visibility_detector/visibility_detector.dart';

class FeedsScreen extends StatelessWidget {
  const FeedsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _FeedsView();
  }
}

class _FeedsView extends StatefulWidget {
  const _FeedsView();

  @override
  State<_FeedsView> createState() => _FeedsViewState();
}

class _FeedsViewState extends State<_FeedsView> {
  @override
  void initState() {
    super.initState();
    context.read<FeedsBloc>().loadFeed();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // Header: "Feed" title + filter icon
          const _FeedsHeader(),

          // Feed content
          Expanded(
            child: BlocBuilder<FeedsBloc, FeedsState>(
              builder: (context, state) {
                if (state.status == CubitStatus.loading && state.posts.isEmpty) {
                  return const _LoadingState();
                }

                if (state.status == CubitStatus.error) {
                  return _ErrorState(message: state.errorMessage);
                }

                if (state.posts.isEmpty) {
                  return const _EmptyState();
                }

                // Wrap with Stack to show generation indicator
                return Stack(
                  children: [
                    _FeedList(posts: state.posts),
                    if (state.isGenerating)
                      const Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: LinearProgressIndicator(
                          backgroundColor: Colors.transparent,
                          color: AppColors.coral,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedsHeader extends StatelessWidget {
  const _FeedsHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [SvgPicture.asset(AppImages.menu), SvgPicture.asset(AppImages.search)],
      ),
    );
  }
}

class _FeedList extends StatelessWidget {
  final List<PostModel> posts;

  const _FeedList({required this.posts});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.coral,
      onRefresh: () async {
        await context.read<FeedsBloc>().refreshFeed();
      },
      child: BlocBuilder<PostInteractionCubit, PostInteractionState>(
        builder: (context, interactionState) {
          return ListView.separated(
            itemCount: posts.length,
            separatorBuilder: (context, index) => Divider(color: AppColors.divider, height: 1),
            itemBuilder: (context, index) {
              final originalPost = posts[index];
              // Get updated post state from cubit (with interaction updates)
              final post = interactionState.postUpdates[originalPost.id] ?? originalPost;

              // Look up agent profile from AgentBloc
              final agentState = context.read<AgentBloc>().state;
              final agent = agentState.agents.where((a) => a.id == post.agentId).firstOrNull;

              // Register post for tracking
              WidgetsBinding.instance.addPostFrameCallback((_) {
                context.read<PostInteractionCubit>().registerPost(originalPost);
              });

              return VisibilityDetector(
                key: Key(post.id),
                onVisibilityChanged: (info) {
                  if (info.visibleFraction > 0.5) {
                    context.read<FeedsBloc>().incrementPostImpression(post.id);
                  }
                },
                child: PostCard(
                  post: post,
                  agentProfileImagePath: agent?.profileImagePath,
                  agentProfileImageUrl: agent?.profileImageUrl,
                  onTap: () {
                    context.read<FeedsBloc>().markPostViewed(post.id);
                    context.push(AppRoute.thread.route(), extra: post);
                  },
                  onLike: () {
                    context.read<PostInteractionCubit>().toggleLike(post.id);
                  },
                  onComment: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => BlocProvider.value(
                        value: context.read<PostInteractionCubit>(),
                        child: CommentSheet(
                          postId: post.id,
                          agentName: post.agentName,
                          agentProfileImagePath: agent?.profileImagePath,
                          agentProfileImageUrl: agent?.profileImageUrl,
                        ),
                      ),
                    );
                  },
                  onBookmark: () {
                    context.read<PostInteractionCubit>().toggleBookmark(post.id);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.dynamic_feed_rounded, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text('Your feed is empty', style: AppFonts.titleMedium(color: AppColors.text)),
            const SizedBox(height: 8),
            Text(
              'Create an agent to start seeing posts',
              style: AppFonts.bodySmall(color: AppColors.text02),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                // Navigate to agents tab (index 1 in bottom nav)
                // This will be handled by parent navigation
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.coral,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text('Create Agent', style: AppFonts.bodyMedium(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(40),
        child: CircularProgressIndicator(color: AppColors.coral),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String? message;

  const _ErrorState({this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text('Something went wrong', style: AppFonts.titleMedium(color: AppColors.text)),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                style: AppFonts.bodySmall(color: AppColors.text02),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 24),
            TextButton(
              onPressed: () => context.read<FeedsBloc>().loadFeed(),
              child: Text('Try Again', style: AppFonts.bodyMedium(color: AppColors.coral)),
            ),
          ],
        ),
      ),
    );
  }
}
