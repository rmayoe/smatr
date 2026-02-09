import 'package:equatable/equatable.dart';

/// Model for a comment on a post
class PostCommentModel with EquatableMixin {
  final String id;
  final String postId;
  final String userId;
  final String userName;
  final String text;
  final DateTime createdAt;
  final bool isAiResponse;
  final String? agentProfileImagePath; // For AI comments - agent's profile image
  final String? agentProfileImageUrl; // For AI comments - fallback URL
  final String? linkedUserCommentId; // For AI comments - links to the user comment it responds to

  const PostCommentModel({
    required this.id,
    required this.postId,
    required this.userId,
    required this.userName,
    required this.text,
    required this.createdAt,
    this.isAiResponse = false,
    this.agentProfileImagePath,
    this.agentProfileImageUrl,
    this.linkedUserCommentId,
  });

  PostCommentModel copyWith({
    String? id,
    String? postId,
    String? userId,
    String? userName,
    String? text,
    DateTime? createdAt,
    bool? isAiResponse,
    String? agentProfileImagePath,
    String? agentProfileImageUrl,
    String? linkedUserCommentId,
  }) {
    return PostCommentModel(
      id: id ?? this.id,
      postId: postId ?? this.postId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
      isAiResponse: isAiResponse ?? this.isAiResponse,
      agentProfileImagePath: agentProfileImagePath ?? this.agentProfileImagePath,
      agentProfileImageUrl: agentProfileImageUrl ?? this.agentProfileImageUrl,
      linkedUserCommentId: linkedUserCommentId ?? this.linkedUserCommentId,
    );
  }

  @override
  List<Object?> get props => [
    id,
    postId,
    userId,
    userName,
    text,
    createdAt,
    isAiResponse,
    agentProfileImagePath,
    agentProfileImageUrl,
    linkedUserCommentId,
  ];
}
