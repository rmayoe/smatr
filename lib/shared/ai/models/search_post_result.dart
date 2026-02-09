import 'package:practae/shared/ai/models/search_result.dart';
import 'package:practae/shared/domain/models/post_content.dart';

/// Result model for AI-generated post with search grounding
/// Similar to ImagePostResult but with search results instead of image
class SearchPostResult {
  final List<PostContent> contents;
  final List<SearchResult> searchResults;
  final String? searchSuggestionHtml;
  final List<String> searchQueries;
  final double score;

  const SearchPostResult({
    required this.contents,
    required this.searchResults,
    this.searchSuggestionHtml,
    this.searchQueries = const [],
    required this.score,
  });

  bool get isThread => contents.length > 1;
  bool get hasSearchResults => searchResults.isNotEmpty;

  /// Get primary search result (most relevant)
  SearchResult? get primaryResult =>
      searchResults.isNotEmpty ? searchResults.first : null;
}
