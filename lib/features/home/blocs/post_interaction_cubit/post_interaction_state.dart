part of 'post_interaction_cubit.dart';

class PostInteractionState extends Equatable {
  /// Map of postId -> updated PostModel with interaction state
  final Map<String, PostModel> postUpdates;

  /// Map of postId -> list of comments
  final Map<String, List<PostCommentModel>> comments;

  /// Whether comments are currently loading
  final bool isLoadingComments;

  /// Whether AI is generating a response
  final bool isGeneratingAiResponse;

  /// ID of the user comment that AI is responding to
  final String? generatingForUserCommentId;

  /// Agent name for the thinking indicator
  final String? generatingAgentName;

  /// Agent profile image path for the thinking indicator
  final String? generatingAgentImagePath;

  /// Agent profile image URL for the thinking indicator
  final String? generatingAgentImageUrl;

  /// ID of the newly added AI comment (for typewriter animation)
  final String? newAiCommentId;

  /// Error message if any
  final String? error;

  const PostInteractionState({
    this.postUpdates = const {},
    this.comments = const {},
    this.isLoadingComments = false,
    this.isGeneratingAiResponse = false,
    this.generatingForUserCommentId,
    this.generatingAgentName,
    this.generatingAgentImagePath,
    this.generatingAgentImageUrl,
    this.newAiCommentId,
    this.error,
  });

  PostInteractionState copyWith({
    Map<String, PostModel>? postUpdates,
    Map<String, List<PostCommentModel>>? comments,
    bool? isLoadingComments,
    bool? isGeneratingAiResponse,
    String? generatingForUserCommentId,
    bool clearGeneratingFor = false,
    String? generatingAgentName,
    String? generatingAgentImagePath,
    String? generatingAgentImageUrl,
    String? newAiCommentId,
    bool clearNewAiCommentId = false,
    String? error,
  }) {
    return PostInteractionState(
      postUpdates: postUpdates ?? this.postUpdates,
      comments: comments ?? this.comments,
      isLoadingComments: isLoadingComments ?? this.isLoadingComments,
      isGeneratingAiResponse: isGeneratingAiResponse ?? this.isGeneratingAiResponse,
      generatingForUserCommentId: clearGeneratingFor
          ? null
          : (generatingForUserCommentId ?? this.generatingForUserCommentId),
      generatingAgentName: clearGeneratingFor
          ? null
          : (generatingAgentName ?? this.generatingAgentName),
      generatingAgentImagePath: clearGeneratingFor
          ? null
          : (generatingAgentImagePath ?? this.generatingAgentImagePath),
      generatingAgentImageUrl: clearGeneratingFor
          ? null
          : (generatingAgentImageUrl ?? this.generatingAgentImageUrl),
      newAiCommentId: clearNewAiCommentId ? null : (newAiCommentId ?? this.newAiCommentId),
      error: error,
    );
  }

  @override
  List<Object?> get props => [
    postUpdates,
    comments,
    isLoadingComments,
    isGeneratingAiResponse,
    generatingForUserCommentId,
    generatingAgentName,
    generatingAgentImagePath,
    generatingAgentImageUrl,
    newAiCommentId,
    error,
  ];
}
