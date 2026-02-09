import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/shared/ai/services/discover_article_service.dart';

part 'discover_article_state.dart';

class DiscoverArticleCubit extends Cubit<DiscoverArticleState> {
  final DiscoverArticleService _service;

  DiscoverArticleCubit({required DiscoverArticleService service})
    : _service = service,
      super(const DiscoverArticleState());

  Future<void> generateArticle({
    required String question,
    required String postTitle,
    required String postContext,
  }) async {
    emit(
      state.copyWith(
        status: DiscoverArticleStatus.loading,
        question: question,
        postTitle: postTitle,
        postContext: postContext,
      ),
    );

    try {
      await _service.init();
      final result = await _service.generateArticle(
        question: question,
        postTitle: postTitle,
        postContext: postContext,
      );

      emit(
        state.copyWith(
          status: DiscoverArticleStatus.loaded,
          title: result.title,
          body: result.body,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: DiscoverArticleStatus.error, errorMessage: e.toString()));
    }
  }

  /// Called when typing animation completes
  void onTypingComplete() {
    emit(state.copyWith(status: DiscoverArticleStatus.complete));
  }

  /// Retry generation with stored context
  void retry() {
    if (state.question.isNotEmpty) {
      generateArticle(
        question: state.question,
        postTitle: state.postTitle,
        postContext: state.postContext,
      );
    }
  }
}
