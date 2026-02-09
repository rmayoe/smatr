import 'package:firebase_ai/firebase_ai.dart';

class GeminiResponse {
  final String? text;
  final List<FunctionCall> functionCalls;
  final List<Part> parts;
  final DateTime timestamp;
  final Map<String, dynamic>? groundingMetadata;

  GeminiResponse({
    this.text,
    required this.functionCalls,
    this.parts = const [],
    required this.timestamp,
    this.groundingMetadata,
  });

  factory GeminiResponse.fromGenerate(GenerateContentResponse response) {
    // Extract grounding metadata if present
    Map<String, dynamic>? groundingMetadata;
    final candidates = response.candidates;
    if (candidates != null && candidates.isNotEmpty) {
      final candidate = candidates.first;
      final gm = candidate.groundingMetadata;
      if (gm != null) {
        groundingMetadata = {
          'webSearchQueries': gm.webSearchQueries,
          'groundingChunks': gm.groundingChunks
              ?.map(
                (c) => {
                  'web': {'uri': c.web?.uri, 'title': c.web?.title},
                },
              )
              .toList(),
          'searchEntryPoint': gm.searchEntryPoint != null
              ? {'renderedContent': gm.searchEntryPoint!.renderedContent}
              : null,
        };
      }
    }

    return GeminiResponse(
      text: response.text,
      functionCalls: response.functionCalls.toList(),
      parts: candidates?.firstOrNull?.content.parts ?? [],
      timestamp: DateTime.now(),
      groundingMetadata: groundingMetadata,
    );
  }
}

class GeminiError {
  final String message;
  GeminiError(this.message);
}
