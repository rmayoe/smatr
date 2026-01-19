import 'package:firebase_ai/firebase_ai.dart';

class GeminiResponse {
  final String? text;
  final List<FunctionCall> functionCalls;
  final DateTime timestamp;

  GeminiResponse({this.text, required this.functionCalls, required this.timestamp});

  factory GeminiResponse.fromGenerate(GenerateContentResponse response) {
    return GeminiResponse(
      text: response.text,
      functionCalls: response.functionCalls.toList(),
      timestamp: DateTime.now(),
    );
  }
}

class GeminiError {
  final String message;
  GeminiError(this.message);
}
