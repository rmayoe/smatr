import 'package:hive/hive.dart';
import 'package:practae/shared/domain/models/post_comment_model.dart';

part 'post_comment_local_entity.g.dart';

@HiveType(typeId: 32)
class PostCommentLocalEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String postId;

  @HiveField(2)
  final String userId;

  @HiveField(3)
  final String userName;

  @HiveField(4)
  final String text;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  final bool? isAiResponse;

  @HiveField(7)
  final String? agentProfileImagePath;

  @HiveField(8)
  final String? agentProfileImageUrl;

  @HiveField(9)
  final String? linkedUserCommentId;

  PostCommentLocalEntity({
    required this.id,
    required this.postId,
    required this.userId,
    required this.userName,
    required this.text,
    required this.createdAt,
    this.isAiResponse,
    this.agentProfileImagePath,
    this.agentProfileImageUrl,
    this.linkedUserCommentId,
  });

  factory PostCommentLocalEntity.fromModel(PostCommentModel model) {
    return PostCommentLocalEntity(
      id: model.id,
      postId: model.postId,
      userId: model.userId,
      userName: model.userName,
      text: model.text,
      createdAt: model.createdAt,
      isAiResponse: model.isAiResponse,
      agentProfileImagePath: model.agentProfileImagePath,
      agentProfileImageUrl: model.agentProfileImageUrl,
      linkedUserCommentId: model.linkedUserCommentId,
    );
  }

  PostCommentModel toModel() {
    return PostCommentModel(
      id: id,
      postId: postId,
      userId: userId,
      userName: userName,
      text: text,
      createdAt: createdAt,
      isAiResponse: isAiResponse ?? false,
      agentProfileImagePath: agentProfileImagePath,
      agentProfileImageUrl: agentProfileImageUrl,
      linkedUserCommentId: linkedUserCommentId,
    );
  }
}
