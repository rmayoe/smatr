import 'package:hive/hive.dart';
import 'package:practae/shared/domain/entities/local/post_content_local_entity.dart';
import 'package:practae/shared/domain/models/post_model.dart';

part 'post_local_entity.g.dart';

@HiveType(typeId: 31)
class PostLocalEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final List<PostContentLocalEntity> contents;

  @HiveField(3)
  final DateTime date;

  @HiveField(4)
  final String agentId;

  @HiveField(5)
  final String agentTitle;

  @HiveField(6)
  final bool viewed;

  @HiveField(7)
  final int impressions;

  @HiveField(8, defaultValue: 'Untitled')
  final String agentName;

  @HiveField(9, defaultValue: 0.5)
  final double score;

  @HiveField(10)
  final String? imagePath;

  // Search result fields - nullable for backward compatibility
  @HiveField(11)
  final String? searchResultUrl;

  @HiveField(12)
  final String? searchResultTitle;

  // Interaction fields - nullable for backward compatibility
  @HiveField(13)
  final int? likeCount;

  @HiveField(14)
  final bool? isLikedByUser;

  @HiveField(15)
  final int? commentCount;

  @HiveField(16)
  final bool? isBookmarkedByUser;

  // Discover more questions - nullable for backward compatibility
  @HiveField(17)
  final List<String>? discoverMoreQuestions;

  // Question this post answers - nullable for backward compatibility
  @HiveField(18)
  final String? question;

  @HiveField(19)
  final String? questionId;

  PostLocalEntity({
    required this.id,
    required this.title,
    required this.contents,
    required this.date,
    required this.agentId,
    required this.agentTitle,
    required this.agentName,
    required this.viewed,
    required this.impressions,
    required this.score,
    this.imagePath,
    this.searchResultUrl,
    this.searchResultTitle,
    this.likeCount,
    this.isLikedByUser,
    this.commentCount,
    this.isBookmarkedByUser,
    this.discoverMoreQuestions,
    this.question,
    this.questionId,
  });

  factory PostLocalEntity.fromModel(PostModel model) {
    return PostLocalEntity(
      id: model.id,
      title: model.title,
      contents: model.contents.map((c) => PostContentLocalEntity.fromModel(c)).toList(),
      date: model.date,
      agentId: model.agentId,
      agentTitle: model.agentTitle,
      agentName: model.agentName,
      viewed: model.viewed,
      impressions: model.impressions,
      score: model.score,
      imagePath: model.imagePath,
      searchResultUrl: model.searchResultUrl,
      searchResultTitle: model.searchResultTitle,
      likeCount: model.likeCount,
      isLikedByUser: model.isLikedByUser,
      commentCount: model.commentCount,
      isBookmarkedByUser: model.isBookmarkedByUser,
      discoverMoreQuestions: model.discoverMoreQuestions.isEmpty
          ? null
          : model.discoverMoreQuestions,
      question: model.question,
      questionId: model.questionId,
    );
  }

  PostModel toModel() {
    return PostModel(
      id: id,
      title: title,
      contents: contents.map((c) => c.toModel()).toList(),
      date: date,
      agentId: agentId,
      agentTitle: agentTitle,
      agentName: agentName,
      viewed: viewed,
      impressions: impressions,
      score: score,
      imagePath: imagePath,
      searchResultUrl: searchResultUrl,
      searchResultTitle: searchResultTitle,
      likeCount: likeCount ?? 0,
      isLikedByUser: isLikedByUser ?? false,
      commentCount: commentCount ?? 0,
      isBookmarkedByUser: isBookmarkedByUser ?? false,
      discoverMoreQuestions: discoverMoreQuestions ?? const [],
      question: question,
      questionId: questionId,
    );
  }
}
