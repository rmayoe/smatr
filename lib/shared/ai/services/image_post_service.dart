import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/services.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/base/base_gemini_service.dart';
import 'package:practae/shared/ai/models/ai_response.dart';
import 'package:practae/shared/ai/models/image_post_result.dart';
import 'package:practae/shared/domain/models/personalize_data_model.dart';
import 'package:practae/shared/domain/models/post_content.dart';
import 'package:practae/shared/utils/logg.dart';

const _log = AppLog('ImagePostService');

/// Interface for ImagePostService to enable dependency injection and testing.
abstract class IImagePostService {
  Future<void> init();
  Future<ImagePostResult> generatePostWithImage({
    required String agentTitle,
    required String agentSummary,
    required List<String> preferredContent,
    List<PersonalizeDataModel>? personalization,
  });

  /// Generate only an image for an existing post based on the image aim
  Future<Uint8List?> generateImageForPost({
    required String agentTitle,
    required String postContent,
    required String imageAim,
  });
}

/// AI service for generating posts with contextual images
class ImagePostService extends BaseGeminiService implements IImagePostService {
  @override
  List<BaseFunctionCall> get functionDeclarations => [];

  @override
  Future<void> init() async {
    final systemPrompt = await rootBundle.loadString('assets/prompts/image_post_system.txt');

    await initialize(
      systemPromptText: systemPrompt,
      modelName: 'gemini-2.5-flash-image',
      enableImageOutput: true,
    );
  }

  @override
  Future<ImagePostResult> generatePostWithImage({
    required String agentTitle,
    required String agentSummary,
    required List<String> preferredContent,
    List<PersonalizeDataModel>? personalization,
  }) async {
    clearHistory();

    final prompt = _buildPrompt(
      agentTitle: agentTitle,
      agentSummary: agentSummary,
      preferredContent: preferredContent,
      personalization: personalization,
    );

    _log.debug('generatePostWithImage', 'Generating post with image for: $agentTitle');

    if (prompt.trim().isEmpty) {
      throw StateError('Cannot generate content: prompt is empty');
    }

    final completer = Completer<ImagePostResult>();
    late StreamSubscription<GeminiResponse> subscription;

    subscription = responseStream.listen(
      (response) {
        _log.debug(
          'generatePostWithImage',
          'Received response with ${response.parts.length} parts',
        );

        final textParts = <String>[];
        Uint8List? imageData;
        String? imageMimeType;

        for (final part in response.parts) {
          if (part is TextPart) {
            textParts.add(part.text);
          } else if (part is InlineDataPart) {
            imageData = part.bytes;
            imageMimeType = part.mimeType;
            _log.debug('generatePostWithImage', 'Found image: ${part.mimeType}');
          }
        }

        // Build content from text parts
        final contents = <PostContent>[];
        for (int i = 0; i < textParts.length; i++) {
          final text = textParts[i].trim();
          if (text.isNotEmpty) {
            contents.add(PostContent(text: text, index: i));
          }
        }

        // If no text content, use response.text as fallback
        if (contents.isEmpty && response.text != null && response.text!.isNotEmpty) {
          contents.add(PostContent(text: response.text!, index: 0));
        }

        if (!completer.isCompleted && contents.isNotEmpty) {
          completer.complete(
            ImagePostResult(
              contents: contents,
              imageData: imageData,
              imageMimeType: imageMimeType,
              score: ImagePostResult.generateScore(),
            ),
          );
        }
        subscription.cancel();
      },
      onError: (error) {
        _log.error('generatePostWithImage', 'Stream error: $error');
        if (!completer.isCompleted) {
          completer.completeError(error);
        }
        subscription.cancel();
      },
    );

    try {
      await sendMessage(prompt);
    } catch (e) {
      _log.error('generatePostWithImage', 'Failed to send message: $e');
      subscription.cancel();
      rethrow;
    }

    return completer.future.timeout(
      const Duration(seconds: 90),
      onTimeout: () {
        subscription.cancel();
        throw TimeoutException('Image post generation timed out');
      },
    );
  }

  String _buildPrompt({
    required String agentTitle,
    required String agentSummary,
    required List<String> preferredContent,
    List<PersonalizeDataModel>? personalization,
  }) {
    final buffer = StringBuffer();

    buffer.writeln('## Agent: $agentTitle');
    buffer.writeln();
    buffer.writeln('### Summary');
    buffer.writeln(agentSummary);
    buffer.writeln();
    buffer.writeln('### Preferred Content Format');
    buffer.writeln(preferredContent.join(', '));
    buffer.writeln();

    if (personalization != null && personalization.isNotEmpty) {
      buffer.writeln('### User Preferences');
      for (final pref in personalization) {
        buffer.writeln('- ${pref.question}: ${pref.selectedAnswers.join(", ")}');
      }
      buffer.writeln();
    }

    buffer.writeln('### Task');
    buffer.writeln('Generate an engaging social post about $agentTitle.');
    buffer.writeln('Include a relevant, descriptive image that illustrates the content.');
    buffer.writeln('For historical topics, show the person or event.');
    buffer.writeln('For educational topics (math, science), show diagrams or visualizations.');

    return buffer.toString();
  }

  @override
  Future<Uint8List?> generateImageForPost({
    required String agentTitle,
    required String postContent,
    required String imageAim,
  }) async {
    clearHistory();

    final prompt = '''
## Task: Generate an image for this social post

### Agent: $agentTitle

### Post Content:
$postContent

### Image Purpose:
$imageAim

Generate ONLY an image that matches the above purpose. Focus on creating a clear, engaging visual that enhances the post content.
''';

    _log.debug('generateImageForPost', 'Generating image for post about: $agentTitle');

    final completer = Completer<Uint8List?>();
    late StreamSubscription<GeminiResponse> subscription;

    subscription = responseStream.listen(
      (response) {
        _log.debug(
          'generateImageForPost',
          'Received response with ${response.parts.length} parts',
        );

        Uint8List? imageData;

        for (final part in response.parts) {
          if (part is InlineDataPart) {
            imageData = part.bytes;
            _log.debug('generateImageForPost', 'Found image: ${part.mimeType}');
            break;
          }
        }

        if (!completer.isCompleted) {
          completer.complete(imageData);
        }
        subscription.cancel();
      },
      onError: (error) {
        _log.error('generateImageForPost', 'Stream error: $error');
        if (!completer.isCompleted) {
          completer.complete(null); // Return null on error instead of throwing
        }
        subscription.cancel();
      },
    );

    try {
      await sendMessage(prompt);
    } catch (e) {
      _log.error('generateImageForPost', 'Failed to send message: $e');
      subscription.cancel();
      return null; // Return null on error
    }

    return completer.future.timeout(
      const Duration(seconds: 90),
      onTimeout: () {
        subscription.cancel();
        _log.error('generateImageForPost', 'Image generation timed out');
        return null; // Return null on timeout
      },
    );
  }
}
