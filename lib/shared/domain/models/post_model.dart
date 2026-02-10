import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:practae/shared/domain/models/post_content.dart';

/// Social feed post model - replaces schedule-based PractaeModel for feeds
class PostModel with EquatableMixin {
  final String id;
  final String title;
  final List<PostContent> contents; // Thread content - like Twitter threads
  final DateTime date;
  final String agentId;
  final String agentTitle;
  final String agentName; // Social media username for display

  // Engagement tracking
  final bool viewed; // Has user opened this post
  final int impressions; // Times shown in feed
  final double score; // 0.0 to 1.0, higher = more priority in feed

  // Image attachment (stored as file path)
  final String? imagePath;

  // Search result link (from grounding)
  final String? searchResultUrl;
  final String? searchResultTitle;

  // Interaction fields
  final int likeCount;
  final bool isLikedByUser;
  final int commentCount;
  final bool isBookmarkedByUser;

  // Discover more questions (generated with post)
  final List<String> discoverMoreQuestions;

  // Question this post answers (nullable for backward compatibility)
  final String? questionId;
  final String? question;

  const PostModel({
    required this.id,
    required this.title,
    required this.contents,
    required this.date,
    required this.agentId,
    required this.agentTitle,
    required this.agentName,
    this.viewed = false,
    this.impressions = 0,
    this.score = 0.0,
    this.imagePath,
    this.searchResultUrl,
    this.searchResultTitle,
    this.likeCount = 0,
    this.isLikedByUser = false,
    this.commentCount = 0,
    this.isBookmarkedByUser = false,
    this.discoverMoreQuestions = const [],
    this.questionId,
    this.question,
  });

  /// Returns true if post should be shown in feed
  /// Posts are hidden when viewed AND impressions >= 2
  bool get shouldShowInFeed => !viewed || impressions < 2;

  /// Returns true if this post is a thread (multiple content pieces)
  bool get isThread => contents.length > 1;

  /// Get preview text (first content piece)
  String get previewText => contents.isNotEmpty ? contents.first.text : '';

  /// Total number of content pieces in thread
  int get threadLength => contents.length;

  /// Returns true if post has an attached image
  bool get hasImage => imagePath != null && imagePath!.isNotEmpty;

  /// Get image file (check exists before using)
  File? get imageFile => imagePath != null ? File(imagePath!) : null;

  /// Returns true if post has a search result link
  bool get hasSearchResult => searchResultUrl != null && searchResultUrl!.isNotEmpty;

  PostModel copyWith({
    String? id,
    String? title,
    List<PostContent>? contents,
    DateTime? date,
    String? agentId,
    String? agentTitle,
    String? agentName,
    bool? viewed,
    int? impressions,
    double? score,
    String? imagePath,
    String? searchResultUrl,
    String? searchResultTitle,
    int? likeCount,
    bool? isLikedByUser,
    int? commentCount,
    bool? isBookmarkedByUser,
    List<String>? discoverMoreQuestions,
    String? questionId,
    String? question,
  }) {
    return PostModel(
      id: id ?? this.id,
      title: title ?? this.title,
      contents: contents ?? this.contents,
      date: date ?? this.date,
      agentId: agentId ?? this.agentId,
      agentTitle: agentTitle ?? this.agentTitle,
      agentName: agentName ?? this.agentName,
      viewed: viewed ?? this.viewed,
      impressions: impressions ?? this.impressions,
      score: score ?? this.score,
      imagePath: imagePath ?? this.imagePath,
      searchResultUrl: searchResultUrl ?? this.searchResultUrl,
      searchResultTitle: searchResultTitle ?? this.searchResultTitle,
      likeCount: likeCount ?? this.likeCount,
      isLikedByUser: isLikedByUser ?? this.isLikedByUser,
      commentCount: commentCount ?? this.commentCount,
      isBookmarkedByUser: isBookmarkedByUser ?? this.isBookmarkedByUser,
      discoverMoreQuestions: discoverMoreQuestions ?? this.discoverMoreQuestions,
      questionId: questionId ?? this.questionId,
      question: question ?? this.question,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    contents,
    date,
    agentId,
    agentTitle,
    agentName,
    viewed,
    impressions,
    score,
    imagePath,
    searchResultUrl,
    searchResultTitle,
    likeCount,
    isLikedByUser,
    commentCount,
    isBookmarkedByUser,
    discoverMoreQuestions,
    questionId,
    question,
  ];
}
