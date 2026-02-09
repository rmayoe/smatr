import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/services.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/base/base_gemini_service.dart';
import 'package:practae/shared/ai/models/agent_persona_response.dart';
import 'package:practae/shared/ai/models/ai_response.dart';
import 'package:practae/shared/utils/logg.dart';

const _log = AppLog('AgentPersonaService');

/// Service for generating agent persona with profile picture
class AgentPersonaService extends BaseGeminiService {
  @override
  List<BaseFunctionCall> get functionDeclarations => [];

  Future<void> init() async {
    final systemPrompt = await rootBundle.loadString('assets/prompts/agent_persona_system.txt');
    await initialize(
      systemPromptText: systemPrompt,
      modelName: 'gemini-2.5-flash-image',
      enableImageOutput: true,
    );
  }

  /// Generate persona traits + profile image for the agent
  /// Returns AgentPersonaResult with text fields and image bytes
  Future<AgentPersonaResult> generatePersona(String topic) async {
    clearHistory();

    final prompt =
        '''
Generate a persona for an AI agent about: $topic

Provide:
1. USERNAME: A catchy social media style username (like Twitter usernames)
2. PERSONA: A 2-3 sentence description of who this agent is
3. UNSPLASH_URL: A relevant Unsplash image URL for fallback profile (format: https://images.unsplash.com/photo-XXXXX?w=400)
4. IMAGE: Generate a profile picture for this agent

Format your text response as:
USERNAME: [username here]
PERSONA: [description here]
UNSPLASH_URL: [unsplash url here]

Then generate a matching profile image.
''';

    _log.debug('generatePersona', 'Generating persona for: $topic');

    final completer = Completer<AgentPersonaResult>();
    late StreamSubscription<GeminiResponse> subscription;

    String? accumulatedText;
    Uint8List? imageData;
    String? imageMimeType;

    subscription = responseStream.listen(
      (response) {
        _log.debug('generatePersona', 'Received response with ${response.parts.length} parts');

        for (final part in response.parts) {
          if (part is TextPart) {
            accumulatedText = (accumulatedText ?? '') + part.text;
          } else if (part is InlineDataPart) {
            imageData = part.bytes;
            imageMimeType = part.mimeType;
            _log.debug('generatePersona', 'Found image: ${part.mimeType}');
          }
        }

        // Fallback to response.text if no accumulated text
        accumulatedText ??= response.text;

        // Only complete when we have the image (text + image generation)
        if (imageData != null && !completer.isCompleted) {
          final parsed = _parseTextResponse(accumulatedText ?? '');
          completer.complete(
            AgentPersonaResult(
              username: parsed.username,
              personaDescription: parsed.personaDescription,
              profileImageData: imageData,
              profileImageMimeType: imageMimeType,
              fallbackImageUrl: parsed.fallbackImageUrl,
            ),
          );
          subscription.cancel();
        }
      },
      onError: (error) {
        _log.error('generatePersona', 'Stream error: $error');
        if (!completer.isCompleted) {
          completer.completeError(error);
        }
        subscription.cancel();
      },
      onDone: () {
        // If stream ends without image, complete with text only
        if (!completer.isCompleted) {
          final parsed = _parseTextResponse(accumulatedText ?? '');
          completer.complete(
            AgentPersonaResult(
              username: parsed.username,
              personaDescription: parsed.personaDescription,
              profileImageData: imageData,
              profileImageMimeType: imageMimeType,
              fallbackImageUrl: parsed.fallbackImageUrl,
            ),
          );
        }
      },
    );

    try {
      await sendMessage(prompt);
    } catch (e) {
      _log.error('generatePersona', 'Failed to send message: $e');
      subscription.cancel();
      rethrow;
    }

    return completer.future.timeout(
      const Duration(seconds: 60),
      onTimeout: () {
        subscription.cancel();
        throw TimeoutException('Persona generation timed out');
      },
    );
  }

  /// Regenerate just the profile picture
  Future<Uint8List?> regenerateProfileImage(String topic, String personaDescription) async {
    clearHistory();

    final prompt =
        '''
Generate a profile picture for an AI agent:
Topic: $topic
Persona: $personaDescription

Generate a professional, appealing profile image that represents this agent.
''';

    final completer = Completer<Uint8List?>();
    late StreamSubscription<GeminiResponse> subscription;

    subscription = responseStream.listen(
      (response) {
        Uint8List? imageData;
        for (final part in response.parts) {
          if (part is InlineDataPart) {
            imageData = part.bytes;
            break;
          }
        }
        if (!completer.isCompleted) {
          completer.complete(imageData);
        }
        subscription.cancel();
      },
      onError: (error) {
        if (!completer.isCompleted) {
          completer.completeError(error);
        }
        subscription.cancel();
      },
    );

    await sendMessage(prompt);

    return completer.future.timeout(
      const Duration(seconds: 45),
      onTimeout: () {
        subscription.cancel();
        return null;
      },
    );
  }

  _ParsedPersona _parseTextResponse(String text) {
    String username = '';
    String personaDescription = '';
    String? fallbackUrl;

    // Parse USERNAME: and PERSONA: from response
    final usernameMatch = RegExp(
      r'USERNAME:\s*(.+?)(?:\n|PERSONA:|$)',
      caseSensitive: false,
    ).firstMatch(text);
    final personaMatch = RegExp(
      r'PERSONA:\s*(.+?)(?:\n\n|UNSPLASH_URL:|$)',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(text);
    final unsplashMatch = RegExp(
      r'UNSPLASH_URL:\s*(https://images\.unsplash\.com/[^\s\n]+)',
      caseSensitive: false,
    ).firstMatch(text);

    if (usernameMatch != null) {
      username = usernameMatch.group(1)?.trim() ?? '';
    }
    if (personaMatch != null) {
      personaDescription = personaMatch.group(1)?.trim() ?? '';
    }
    if (unsplashMatch != null) {
      fallbackUrl = unsplashMatch.group(1)?.trim();
    }

    // Fallback: if no structured format, use whole text as persona
    if (personaDescription.isEmpty && text.isNotEmpty) {
      personaDescription = text.trim();
    }

    return _ParsedPersona(
      username: username,
      personaDescription: personaDescription,
      fallbackImageUrl: fallbackUrl,
    );
  }
}

class _ParsedPersona {
  final String username;
  final String personaDescription;
  final String? fallbackImageUrl;
  const _ParsedPersona({
    required this.username,
    required this.personaDescription,
    this.fallbackImageUrl,
  });
}
