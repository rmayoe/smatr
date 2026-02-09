import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/services.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/functions/empty_function_call.dart';
import 'package:practae/shared/ai/models/ai_response.dart';
import 'package:practae/shared/utils/logg.dart';

// Re-export FunctionCall for easy access
export 'package:firebase_ai/firebase_ai.dart' show FunctionCall;

const _log = AppLog('GeminiService');

/// Service class for managing Gemini AI interactions
abstract class BaseGeminiService {
  BaseGeminiService();

  late GenerativeModel _model;
  late ChatSession _chat;

  final StreamController<GeminiResponse> _responseController = StreamController.broadcast();
  Stream<GeminiResponse> get responseStream => _responseController.stream;

  // Override this class with function declaration list
  List<BaseFunctionCall> get functionDeclarations;

  Future<void> initialize({
    String? systemPromptFile,
    String? systemPromptText,
    bool onlyFunctionCalls = false,
    String modelName = 'models/gemini-2.5-flash',
    bool enableImageOutput = false,
    bool useGoogleSearch = false,
  }) async {
    _log.debug(
      'initialize',
      'Initializing Gemini service with model: $modelName ${functionDeclarations.length}',
    );

    final ai = FirebaseAI.googleAI();

    final String? promptText;
    if (systemPromptFile != null) {
      promptText = await rootBundle.loadString(systemPromptFile);
    } else if (systemPromptText != null) {
      promptText = systemPromptText;
    } else {
      promptText = null;
    }

    // Build tools list
    final List<Tool> tools = [];

    // Add function declarations if present
    if (functionDeclarations.isNotEmpty) {
      tools.add(
        Tool.functionDeclarations(functionDeclarations.map((e) => e.toDeclaration()).toList()),
      );
    }

    // Add Google Search tool for grounding
    if (useGoogleSearch) {
      tools.add(Tool.googleSearch());
    }

    _model = ai.generativeModel(
      model: modelName,
      tools: tools.isEmpty ? null : tools,
      systemInstruction: promptText != null ? Content.text(promptText) : null,
      generationConfig: GenerationConfig(
        temperature: 0.55,
        responseModalities: enableImageOutput
            ? [ResponseModalities.text, ResponseModalities.image]
            : null,
      ),
      toolConfig: onlyFunctionCalls
          ? ToolConfig(
              functionCallingConfig: FunctionCallingConfig.any(
                functionDeclarations.map((f) => f.name).toSet(),
              ),
            )
          : null,
    );

    _chat = _model.startChat();
    _log.debug('initialize', 'Chat session started successfully');
  }

  /// Sends a message to Gemini and emits response to stream
  Future<void> sendMessage(String text) async {
    try {
      _log.debug('sendMessage', 'Sending message to Gemini ($text)');
      final response = await _chat.sendMessage(Content.text(text));

      if (response.text != null && response.text!.isNotEmpty) {
        _log.out('sendMessage', 'Response preview: ${response.text}');
      }

      _log.out(
        'sendMessage',
        'Function calls: ${response.functionCalls.map((e) => e.name).toList()}',
      );

      _responseController.add(GeminiResponse.fromGenerate(response));
      await _handleFunctionCalls(response.functionCalls.toList());
    } catch (e, trace) {
      _log.error('sendMessage', 'Failed to send message to Gemini: $e', trace);
      _responseController.addError(GeminiError(e.toString()));
    }
  }

  /// Handles function calls from Gemini response
  Future<void> _handleFunctionCalls(List<FunctionCall> functionCalls) async {
    for (final call in functionCalls) {
      final function = functionDeclarations.firstWhere(
        (e) => e.name == call.name,
        orElse: () => EmptyFunctionCall(),
      );

      // Skip client-side functions - they're handled by the UI
      if (function.isClientSide) {
        continue;
      }

      final result = await function.handleCall(call.args);
      await sendFunctionResponse(call.name, result);
    }
  }

  /// Sends a function response back to Gemini
  Future<void> sendFunctionResponse(String name, Map<String, dynamic> result) async {
    _log.debug('sendFunctionResponse', 'Sending function response for: $name');

    try {
      final response = await _chat.sendMessage(Content.functionResponse(name, result));

      _log.out('sendFunctionResponse', 'Next function calls: ${response.functionCalls.toList()}');
      _responseController.add(GeminiResponse.fromGenerate(response));
      await _handleFunctionCalls(response.functionCalls.toList());
    } catch (e, trace) {
      _log.error('sendFunctionResponse', 'Failed to send function response: $e', trace);
      _responseController.addError(GeminiError(e.toString()));
    }
  }

  /// Clears the chat history by creating a new chat session
  void clearHistory() => _chat = _model.startChat();

  void dispose() => _responseController.close();
}
