/// Model for a single search/grounding result source
class SearchResult {
  final String uri;
  final String title;

  const SearchResult({
    required this.uri,
    required this.title,
  });

  /// Parse from groundingChunks web object
  factory SearchResult.fromGroundingChunk(dynamic chunk) {
    if (chunk is! Map) return const SearchResult(uri: '', title: '');
    final web = chunk['web'] as Map<String, dynamic>?;
    return SearchResult(
      uri: web?['uri']?.toString() ?? '',
      title: web?['title']?.toString() ?? '',
    );
  }

  /// Parse list from groundingChunks array
  static List<SearchResult> parseFromChunks(List<dynamic>? chunks) {
    if (chunks == null) return [];
    return chunks
        .map((c) => SearchResult.fromGroundingChunk(c))
        .where((r) => r.uri.isNotEmpty)
        .toList();
  }
}
