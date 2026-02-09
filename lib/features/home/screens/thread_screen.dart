import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:practae/features/agent/blocs/agent_bloc.dart';
import 'package:practae/features/home/blocs/post_interaction_cubit/post_interaction_cubit.dart';
import 'package:practae/features/home/widgets/post_card.dart';
import 'package:practae/routing/routes/route.dart';
import 'package:practae/shared/domain/models/post_comment_model.dart';
import 'package:practae/shared/domain/models/post_model.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/app_images.dart';
import 'package:practae/widgets/typewriter_text.dart';

/// Displays full thread content when post card is tapped
class ThreadScreen extends StatefulWidget {
  final PostModel post;

  const ThreadScreen({required this.post, super.key});

  @override
  State<ThreadScreen> createState() => _ThreadScreenState();
}

class _ThreadScreenState extends State<ThreadScreen> {
  final TextEditingController _questionController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Load existing comments for this post
    context.read<PostInteractionCubit>().loadComments(widget.post.id);
  }

  @override
  void dispose() {
    _questionController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleSendQuestion() {
    final text = _questionController.text.trim();
    if (text.isEmpty) return;

    // Look up agent profile
    final agentState = context.read<AgentBloc>().state;
    final agent = agentState.agents.where((a) => a.id == widget.post.agentId).firstOrNull;

    // Add the comment via cubit with agent info
    context.read<PostInteractionCubit>().addComment(
      widget.post.id,
      text,
      agentName: widget.post.agentName,
      agentImagePath: agent?.profileImagePath,
      agentImageUrl: agent?.profileImageUrl,
    );
    _questionController.clear();
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PostInteractionCubit, PostInteractionState>(
      builder: (context, state) {
        final comments = state.comments[widget.post.id] ?? [];
        final isGeneratingAi = state.isGeneratingAiResponse;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            surfaceTintColor: Colors.transparent,
            leading: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Center(
                child: GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    width: 25,
                    height: 25,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Icon(Icons.chevron_left, color: AppColors.text, size: 18),
                  ),
                ),
              ),
            ),
            title: Text(
              'Thread',
              style: AppFonts.bodyMedium().copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
            centerTitle: true,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Center(child: Icon(Icons.tune, color: AppColors.text, size: 16)),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Main post (first item)
                      PostCard(post: widget.post, threadView: true),
                      const Divider(height: 1, color: AppColors.divider),
                      const SizedBox(height: 4),
                      const Divider(height: 1, color: AppColors.divider),

                      // Reply posts (remaining items)
                      ...widget.post.contents.skip(1).toList().asMap().entries.map((entry) {
                        final index = entry.key;
                        final content = entry.value;
                        return PostCard(
                          post: widget.post,
                          content: content.text,
                          contentIndex: index + 2,
                        );
                      }),

                      const Divider(height: 1, color: AppColors.lightGrey2),

                      // Comments section (inline like Twitter)
                      if (comments.isNotEmpty || isGeneratingAi)
                        _CommentsSection(
                          comments: comments,
                          isGeneratingAi: isGeneratingAi,
                          generatingForUserCommentId: state.generatingForUserCommentId,
                          generatingAgentName: state.generatingAgentName,
                          generatingAgentImagePath: state.generatingAgentImagePath,
                          generatingAgentImageUrl: state.generatingAgentImageUrl,
                          newAiCommentId: state.newAiCommentId,
                          onTypewriterComplete: () =>
                              context.read<PostInteractionCubit>().clearNewAiCommentId(),
                        ),

                      _buildDiscoverMoreSection(),
                    ],
                  ),
                ),
              ),
              _buildBottomInput(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDiscoverMoreSection() {
    // Hide section if no questions
    if (widget.post.discoverMoreQuestions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Discover More',
                style: AppFonts.bodyMedium().copyWith(fontWeight: FontWeight.w600),
              ),
              Icon(Icons.add_circle_outline, color: AppColors.text, size: 20),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.lightGrey2),
        ...widget.post.discoverMoreQuestions.map(
          (question) => Column(
            children: [
              _DiscoverItem(
                title: question,
                onTap: () => context.push(
                  AppRoute.discoverArticle.route(),
                  extra: DiscoverArticleData(
                    question: question,
                    postTitle: widget.post.title,
                    postContext: widget.post.previewText,
                    agentName: widget.post.agentName,
                  ),
                ),
              ),
              const Divider(height: 1, color: AppColors.lightGrey2),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomInput() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(32),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _questionController,
                focusNode: _focusNode,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _handleSendQuestion(),
                decoration: InputDecoration(
                  hintText: 'Ask questions',
                  hintStyle: AppFonts.bodySmall(color: AppColors.text02),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.all(8),
                ),
                style: AppFonts.bodySmall(color: AppColors.text),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _handleSendQuestion,
              child: Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_upward, size: 18, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Discover more item widget
class _DiscoverItem extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;

  const _DiscoverItem({required this.title, this.onTap});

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
            Expanded(
              child: Text(title, style: AppFonts.bodySmall(color: AppColors.text01)),
            ),
            Icon(Icons.chevron_right, color: AppColors.text02, size: 18),
          ],
        ),
      ),
    );
  }
}

/// Page indicator badge

/// Single action button
class _ThreadActionButton extends StatelessWidget {
  final String icon;
  final String? label;

  const _ThreadActionButton({required this.icon, this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SvgPicture.asset(
          icon,
          colorFilter: ColorFilter.mode(Colors.grey.shade700, BlendMode.srcIn),
        ),
        if (label != null) ...[
          const SizedBox(width: 6),
          Text(
            label!,
            style: AppFonts.bodySmall(
              color: AppColors.text01,
            ).copyWith(fontWeight: FontWeight.w500),
          ),
        ],
      ],
    );
  }
}

/// Inline comments section (Twitter-style)
class _CommentsSection extends StatelessWidget {
  final List<PostCommentModel> comments;
  final bool isGeneratingAi;
  final String? generatingForUserCommentId;
  final String? generatingAgentName;
  final String? generatingAgentImagePath;
  final String? generatingAgentImageUrl;
  final String? newAiCommentId;
  final VoidCallback? onTypewriterComplete;

  const _CommentsSection({
    required this.comments,
    required this.isGeneratingAi,
    this.generatingForUserCommentId,
    this.generatingAgentName,
    this.generatingAgentImagePath,
    this.generatingAgentImageUrl,
    this.newAiCommentId,
    this.onTypewriterComplete,
  });

  /// Group comments into pairs: user comment + its linked AI response
  /// Sorted by user comment date (newest first)
  List<_CommentPair> _buildCommentPairs(List<PostCommentModel> comments) {
    // Separate user comments and AI responses
    final userComments = comments.where((c) => !c.isAiResponse).toList();
    final aiResponses = comments.where((c) => c.isAiResponse).toList();

    // Create a map of userCommentId -> aiResponse for quick lookup
    final aiResponseMap = <String, PostCommentModel>{};
    for (final ai in aiResponses) {
      if (ai.linkedUserCommentId != null) {
        aiResponseMap[ai.linkedUserCommentId!] = ai;
      }
    }

    // Sort user comments by date (newest first)
    userComments.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    // Build pairs
    return userComments.map((userComment) {
      return _CommentPair(userComment: userComment, aiResponse: aiResponseMap[userComment.id]);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final commentPairs = _buildCommentPairs(comments);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Comments header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Text(
            'Comments',
            style: AppFonts.bodyMedium().copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        const Divider(height: 1, color: AppColors.lightGrey2),

        // Comment pairs list
        ...commentPairs.map((pair) {
          final isNewAi = pair.aiResponse?.id == newAiCommentId;
          final isGeneratingForThis =
              isGeneratingAi && generatingForUserCommentId == pair.userComment.id;
          return _ThreadCommentPair(
            pair: pair,
            useTypewriter: isNewAi,
            isGenerating: isGeneratingForThis,
            generatingAgentName: generatingAgentName,
            generatingAgentImagePath: generatingAgentImagePath,
            generatingAgentImageUrl: generatingAgentImageUrl,
            onTypewriterComplete: isNewAi ? onTypewriterComplete : null,
          );
        }),

        if (comments.isNotEmpty || isGeneratingAi)
          const Divider(height: 1, color: AppColors.lightGrey2),
      ],
    );
  }
}

/// Represents a user comment paired with its AI response
class _CommentPair {
  final PostCommentModel userComment;
  final PostCommentModel? aiResponse;

  _CommentPair({required this.userComment, this.aiResponse});
}

/// Comment pair widget - user comment + AI response (PostCard style)
class _ThreadCommentPair extends StatelessWidget {
  final _CommentPair pair;
  final bool useTypewriter;
  final bool isGenerating;
  final String? generatingAgentName;
  final String? generatingAgentImagePath;
  final String? generatingAgentImageUrl;
  final VoidCallback? onTypewriterComplete;

  const _ThreadCommentPair({
    required this.pair,
    this.useTypewriter = false,
    this.isGenerating = false,
    this.generatingAgentName,
    this.generatingAgentImagePath,
    this.generatingAgentImageUrl,
    this.onTypewriterComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // User comment
        _UserComment(comment: pair.userComment),

        // Show thinking indicator when generating for this comment
        if (isGenerating && pair.aiResponse == null)
          _AiThinkingIndicator(
            agentName: generatingAgentName,
            profileImagePath: generatingAgentImagePath,
            profileImageUrl: generatingAgentImageUrl,
          ),

        // AI response (if available) - styled like PostCard
        if (pair.aiResponse != null)
          _AiResponseCard(
            comment: pair.aiResponse!,
            useTypewriter: useTypewriter,
            onTypewriterComplete: onTypewriterComplete,
          ),
      ],
    );
  }
}

/// User comment widget
class _UserComment extends StatelessWidget {
  final PostCommentModel comment;

  const _UserComment({required this.comment});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=${comment.userId.hashCode}'),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      comment.userName,
                      style: AppFonts.bodySmall().copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _formatTimeAgo(comment.createdAt),
                      style: AppFonts.bodyXS(color: AppColors.text02),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  comment.text,
                  style: AppFonts.bodySmall(color: AppColors.text01).copyWith(height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 7) {
      return '${(difference.inDays / 7).floor()}w';
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m';
    } else {
      return 'now';
    }
  }
}

/// AI response card - styled exactly like PostCard
class _AiResponseCard extends StatelessWidget {
  final PostCommentModel comment;
  final bool useTypewriter;
  final VoidCallback? onTypewriterComplete;

  const _AiResponseCard({
    required this.comment,
    this.useTypewriter = false,
    this.onTypewriterComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Agent Avatar & Header (exactly like PostCard)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAgentAvatar(),
              const SizedBox(width: 10),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        comment.userName,
                        style: AppFonts.bodyMedium().copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 7),
                      SvgPicture.asset(
                        AppImages.shutter,
                        colorFilter: ColorFilter.mode(Colors.grey.shade600, BlendMode.srcIn),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        _formatTimeAgo(comment.createdAt),
                        style: AppFonts.bodySmall(color: AppColors.text02),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 5),
          // Content - with typewriter for new AI comments (like PostCard content padding)
          Padding(
            padding: const EdgeInsets.only(left: 47),
            child: useTypewriter
                ? TypewriterText(
                    text: comment.text,
                    style: AppFonts.bodySmall(color: AppColors.text200).copyWith(height: 1.6),
                    onComplete: onTypewriterComplete,
                  )
                : Text(
                    comment.text,
                    style: AppFonts.bodySmall(color: AppColors.text200).copyWith(height: 1.6),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgentAvatar() {
    final imagePath = comment.agentProfileImagePath;
    final imageUrl = comment.agentProfileImageUrl;

    ImageProvider imageProvider;
    if (imagePath != null && imagePath.isNotEmpty) {
      final file = File(imagePath);
      if (file.existsSync()) {
        imageProvider = FileImage(file);
      } else if (imageUrl != null && imageUrl.isNotEmpty) {
        imageProvider = NetworkImage(imageUrl);
      } else {
        final seed = comment.userName.hashCode.abs() % 1000;
        imageProvider = NetworkImage('https://i.pravatar.cc/150?u=$seed');
      }
    } else if (imageUrl != null && imageUrl.isNotEmpty) {
      imageProvider = NetworkImage(imageUrl);
    } else {
      final seed = comment.userName.hashCode.abs() % 1000;
      imageProvider = NetworkImage('https://i.pravatar.cc/150?u=$seed');
    }

    return Container(
      width: 37,
      height: 37,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade100,
        image: DecorationImage(image: imageProvider, fit: BoxFit.cover),
        boxShadow: [
          BoxShadow(offset: Offset(0, 5), blurRadius: 1, color: Colors.black.withOpacity(0.15)),
        ],
      ),
    );
  }

  String _formatTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 7) {
      return '${(difference.inDays / 7).floor()}w';
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m';
    } else {
      return 'now';
    }
  }
}

/// Widget shown while AI is generating a response - displays agent profile with blinking cursor
class _AiThinkingIndicator extends StatelessWidget {
  final String? agentName;
  final String? profileImagePath;
  final String? profileImageUrl;

  const _AiThinkingIndicator({this.agentName, this.profileImagePath, this.profileImageUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Agent avatar
          _buildAgentAvatar(),
          const SizedBox(width: 10),
          // Agent name and blinking cursor
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    agentName ?? 'Agent',
                    style: AppFonts.bodyMedium().copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 7),
                  SvgPicture.asset(
                    AppImages.shutter,
                    colorFilter: ColorFilter.mode(Colors.grey.shade600, BlendMode.srcIn),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TypewriterCursor(color: AppColors.text01, height: 16, width: 2),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAgentAvatar() {
    ImageProvider imageProvider;

    if (profileImagePath != null && profileImagePath!.isNotEmpty) {
      final file = File(profileImagePath!);
      if (file.existsSync()) {
        imageProvider = FileImage(file);
      } else if (profileImageUrl != null && profileImageUrl!.isNotEmpty) {
        imageProvider = NetworkImage(profileImageUrl!);
      } else {
        final seed = (agentName ?? 'Agent').hashCode.abs() % 1000;
        imageProvider = NetworkImage('https://i.pravatar.cc/150?u=$seed');
      }
    } else if (profileImageUrl != null && profileImageUrl!.isNotEmpty) {
      imageProvider = NetworkImage(profileImageUrl!);
    } else {
      final seed = (agentName ?? 'Agent').hashCode.abs() % 1000;
      imageProvider = NetworkImage('https://i.pravatar.cc/150?u=$seed');
    }

    return Container(
      width: 37,
      height: 37,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade100,
        image: DecorationImage(image: imageProvider, fit: BoxFit.cover),
        boxShadow: [
          BoxShadow(
            offset: Offset(0, 5),
            blurRadius: 1,
            color: Colors.black.withValues(alpha: 0.15),
          ),
        ],
      ),
    );
  }
}
