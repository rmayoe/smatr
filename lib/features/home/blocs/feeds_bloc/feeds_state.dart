part of 'feeds_bloc.dart';

class FeedsState extends Equatable {
  final List<PostModel> posts;
  final CubitStatus status;
  final bool hasMore;
  final String? errorMessage;
  final bool isGenerating; // Track background generation state

  const FeedsState({
    this.posts = const [],
    this.status = CubitStatus.initial,
    this.hasMore = true,
    this.errorMessage,
    this.isGenerating = false,
  });

  FeedsState copyWith({
    List<PostModel>? posts,
    CubitStatus? status,
    bool? hasMore,
    String? errorMessage,
    bool? isGenerating,
  }) {
    return FeedsState(
      posts: posts ?? this.posts,
      status: status ?? this.status,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: errorMessage ?? this.errorMessage,
      isGenerating: isGenerating ?? this.isGenerating,
    );
  }

  @override
  List<Object?> get props => [posts, status, hasMore, errorMessage, isGenerating];
}
