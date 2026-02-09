part of 'discover_article_cubit.dart';

enum DiscoverArticleStatus { initial, loading, loaded, complete, error }

class DiscoverArticleState extends Equatable {
  final DiscoverArticleStatus status;
  final String question;
  final String postTitle;
  final String postContext;
  final String title;
  final String body;
  final String? errorMessage;

  const DiscoverArticleState({
    this.status = DiscoverArticleStatus.initial,
    this.question = '',
    this.postTitle = '',
    this.postContext = '',
    this.title = '',
    this.body = '',
    this.errorMessage,
  });

  bool get isTyping => status == DiscoverArticleStatus.loaded;
  bool get isComplete => status == DiscoverArticleStatus.complete;

  DiscoverArticleState copyWith({
    DiscoverArticleStatus? status,
    String? question,
    String? postTitle,
    String? postContext,
    String? title,
    String? body,
    String? errorMessage,
  }) {
    return DiscoverArticleState(
      status: status ?? this.status,
      question: question ?? this.question,
      postTitle: postTitle ?? this.postTitle,
      postContext: postContext ?? this.postContext,
      title: title ?? this.title,
      body: body ?? this.body,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, question, postTitle, postContext, title, body, errorMessage];
}
