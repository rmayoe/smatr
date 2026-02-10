import 'dart:async';

import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/base/base_gemini_service.dart';
import 'package:practae/shared/ai/functions/generate_suggested_topics_function.dart';
import 'package:practae/shared/ai/models/ai_response.dart';
import 'package:practae/shared/domain/models/suggested_question_model.dart';
import 'package:practae/shared/domain/models/suggested_topic_model.dart';

/// Response model for suggested topics generation
class SuggestedTopicsResponse {
  final List<SuggestedTopicModel> topics;

  SuggestedTopicsResponse({required this.topics});

  factory SuggestedTopicsResponse.fromJson(Map<String, dynamic> json) {
    final topicsList = json['topics'] as List? ?? [];
    return SuggestedTopicsResponse(
      topics: topicsList.map((t) {
        final topicMap = t as Map<String, dynamic>;
        final questionsList = topicMap['questions'] as List? ?? [];
        return SuggestedTopicModel(
          id: topicMap['id'] as String? ?? '',
          topic: topicMap['topic'] as String? ?? '',
          questions: questionsList.map((q) {
            final questionMap = q as Map<String, dynamic>;
            return SuggestedQuestionModel(
              id: questionMap['id'] as String? ?? '',
              question: questionMap['question'] as String? ?? '',
            );
          }).toList(),
        );
      }).toList(),
    );
  }
}

/// Service for generating suggested topics with wow-factor questions
class SuggestedTopicsService extends BaseGeminiService {
  @override
  List<BaseFunctionCall> get functionDeclarations => [GenerateSuggestedTopicsFunction()];

  Future<void> init() async {
    await initialize(
      systemPromptText: _buildSystemPrompt(),
      modelName: 'models/gemini-2.5-flash',
      onlyFunctionCalls: true,
    );
  }

  String _buildSystemPrompt() {
    return '''
You are an expert at generating engaging learning topics and thought-provoking questions.

Your task is to generate 20 sub-topics based on user preferences and main topic area.
For each sub-topic, generate 20 "wow-factor" questions that:
- Spark curiosity and make users want to learn more
- Are thought-provoking and interesting
- Cover different aspects of the topic
- Range from fundamental to advanced concepts
- Include counter-intuitive facts, surprising connections, or mind-bending ideas
- Are phrased as questions that invite exploration

Each question should be something that makes someone say "Wow, I never thought about that!" or "I really want to know the answer to that!"

When generating topics:
- Make them specific enough to be useful but broad enough to have depth
- Cover various aspects and angles of the main interest area
- Consider beginner to advanced progression

Always call the generate_suggested_topics function with your output.
''';
  }

  /// Generate suggested topics based on personalization data
  /// Returns a Future that completes when topics are generated
  Future<SuggestedTopicsResponse> generateTopics(List<String> preferences, String mainTopic) async {
    final completer = Completer<SuggestedTopicsResponse>();

    // Listen for response
    late StreamSubscription<GeminiResponse> subscription;
    subscription = responseStream.listen(
      (response) {
        final generateTopicsCall = response.functionCalls
            .where((call) => call.name == 'generate_suggested_topics')
            .firstOrNull;

        if (generateTopicsCall != null) {
          final result = SuggestedTopicsResponse.fromJson(generateTopicsCall.args);
          if (!completer.isCompleted) {
            completer.complete(result);
          }
          subscription.cancel();
        }
      },
      onError: (error) {
        if (!completer.isCompleted) {
          completer.completeError(error);
        }
        subscription.cancel();
      },
    );

    final prompt =
        '''
Based on these user preferences: ${preferences.join(', ')}
And main topic: $mainTopic

Generate 6 interesting sub-topics and 6 wow-factor questions per topic.
Make the questions intriguing, thought-provoking, and cover various aspects from basic to advanced.
''';

    await sendMessage(prompt);

    return completer.future;
  }
}
