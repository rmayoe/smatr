import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:practae/features/home/blocs/post_interaction_cubit/post_interaction_cubit.dart';
import 'package:practae/shared/domain/models/post_comment_model.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/app_images.dart';
import 'package:practae/widgets/loading_indicator.dart';
import 'package:practae/widgets/typewriter_text.dart';

/// Represents a user comment paired with its AI response
class CommentPair {
  final PostCommentModel userComment;
  final PostCommentModel? aiResponse;

  CommentPair({required this.userComment, this.aiResponse});
}

/// Bottom sheet for viewing and adding comments on a post
class CommentSheet extends StatefulWidget {
  final String postId;
  final String? agentName;
  final String? agentProfileImagePath;
  final String? agentProfileImageUrl;

  const CommentSheet({
    required this.postId,
    this.agentName,
    this.agentProfileImagePath,
    this.agentProfileImageUrl,
    super.key,
  });

  @override
  State<CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<CommentSheet> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    context.read<PostInteractionCubit>().loadComments(widget.postId);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleSend() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      context.read<PostInteractionCubit>().addComment(
        widget.postId,
        text,
        agentName: widget.agentName,
        agentImagePath: widget.agentProfileImagePath,
        agentImageUrl: widget.agentProfileImageUrl,
      );
      _controller.clear();
      _focusNode.unfocus();
    }
  }

  /// Group comments into pairs: user comment + its linked AI response
  /// Sorted by user comment date (newest first)
  List<CommentPair> _buildCommentPairs(List<PostCommentModel> comments) {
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
      return CommentPair(userComment: userComment, aiResponse: aiResponseMap[userComment.id]);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PostInteractionCubit, PostInteractionState>(
      builder: (context, state) {
        final rawComments = state.comments[widget.postId] ?? [];
        final commentPairs = _buildCommentPairs(rawComments);
        final isLoading = state.isLoadingComments;
        final newAiCommentId = state.newAiCommentId;
        // Count total comments (user + AI)
        final totalCount = rawComments.length;

        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Drag handle
              const _DragHandle(),

              // Header
              _CommentHeader(count: totalCount),

              // Comments list - shows pairs (user comment + AI response)
              Expanded(
                child: isLoading
                    ? const Center(child: LoadingIndicator())
                    : commentPairs.isEmpty
                    ? const _EmptyComments()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: commentPairs.length,
                        itemBuilder: (context, index) {
                          final pair = commentPairs[index];
                          final isNewAiComment = pair.aiResponse?.id == newAiCommentId;
                          final isGeneratingForThis =
                              state.isGeneratingAiResponse &&
                              state.generatingForUserCommentId == pair.userComment.id;

                          return _CommentPairWidget(
                            pair: pair,
                            useTypewriter: isNewAiComment,
                            isGenerating: isGeneratingForThis,
                            generatingAgentName: state.generatingAgentName,
                            generatingAgentImagePath: state.generatingAgentImagePath,
                            generatingAgentImageUrl: state.generatingAgentImageUrl,
                            onTypewriterComplete: isNewAiComment
                                ? () => context.read<PostInteractionCubit>().clearNewAiCommentId()
                                : null,
                          );
                        },
                      ),
              ),

              // Input field
              _CommentInput(controller: _controller, focusNode: _focusNode, onSend: _handleSend),
            ],
          ),
        );
      },
    );
  }
}

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

class _CommentHeader extends StatelessWidget {
  final int count;

  const _CommentHeader({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Text('Comments', style: AppFonts.titleMedium()),
          const SizedBox(width: 8),
          Text('($count)', style: AppFonts.bodySmall(color: AppColors.text02)),
        ],
      ),
    );
  }
}

class _CommentPairWidget extends StatelessWidget {
  final CommentPair pair;
  final bool useTypewriter;
  final bool isGenerating;
  final String? generatingAgentName;
  final String? generatingAgentImagePath;
  final String? generatingAgentImageUrl;
  final VoidCallback? onTypewriterComplete;

  const _CommentPairWidget({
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
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User comment
          _UserCommentWidget(comment: pair.userComment),

          // Show thinking indicator when generating for this comment
          if (isGenerating && pair.aiResponse == null) ...[
            const SizedBox(height: 8),
            _AiThinkingIndicator(
              agentName: generatingAgentName,
              profileImagePath: generatingAgentImagePath,
              profileImageUrl: generatingAgentImageUrl,
            ),
          ],

          // AI response (if available) - styled like PostCard
          if (pair.aiResponse != null) ...[
            const SizedBox(height: 8),
            _AiResponseCard(
              comment: pair.aiResponse!,
              useTypewriter: useTypewriter,
              onTypewriterComplete: onTypewriterComplete,
            ),
          ],
        ],
      ),
    );
  }
}

/// User comment widget - simple style
class _UserCommentWidget extends StatelessWidget {
  final PostCommentModel comment;

  const _UserCommentWidget({required this.comment});

  @override
  Widget build(BuildContext context) {
    return Row(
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
              const SizedBox(height: 4),
              Text(comment.text, style: AppFonts.bodySmall(color: AppColors.text01)),
            ],
          ),
        ),
      ],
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
              _AgentAvatar(
                agentName: comment.userName,
                profileImagePath: comment.agentProfileImagePath,
                profileImageUrl: comment.agentProfileImageUrl,
              ),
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

/// Agent avatar widget (like PostCard's _AgentAvatar)
class _AgentAvatar extends StatelessWidget {
  final String agentName;
  final String? profileImagePath;
  final String? profileImageUrl;

  const _AgentAvatar({required this.agentName, this.profileImagePath, this.profileImageUrl});

  @override
  Widget build(BuildContext context) {
    ImageProvider imageProvider;

    if (profileImagePath != null && profileImagePath!.isNotEmpty) {
      final file = File(profileImagePath!);
      if (file.existsSync()) {
        imageProvider = FileImage(file);
      } else if (profileImageUrl != null && profileImageUrl!.isNotEmpty) {
        imageProvider = NetworkImage(profileImageUrl!);
      } else {
        final seed = agentName.hashCode.abs() % 1000;
        imageProvider = NetworkImage('https://i.pravatar.cc/150?u=$seed');
      }
    } else if (profileImageUrl != null && profileImageUrl!.isNotEmpty) {
      imageProvider = NetworkImage(profileImageUrl!);
    } else {
      final seed = agentName.hashCode.abs() % 1000;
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
          // Agent avatar (same style as PostCard)
          _AgentAvatar(
            agentName: agentName ?? 'Agent',
            profileImagePath: profileImagePath,
            profileImageUrl: profileImageUrl,
          ),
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
}

class _EmptyComments extends StatelessWidget {
  const _EmptyComments();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text('No comments yet', style: AppFonts.bodyMedium(color: AppColors.text02)),
          const SizedBox(height: 4),
          Text('Be the first to comment!', style: AppFonts.bodyXS(color: AppColors.text03)),
        ],
      ),
    );
  }
}

class _CommentInput extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;

  const _CommentInput({required this.controller, required this.focusNode, required this.onSend});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Add a comment...',
                  hintStyle: AppFonts.bodySmall(color: AppColors.text03),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                onSubmitted: (_) => onSend(),
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: onSend,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AppColors.coral, shape: BoxShape.circle),
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
