import 'package:firebase_ai/firebase_ai.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';

/// Function call for generating suggested topics with wow-factor questions
class GenerateSuggestedTopicsFunction extends BaseFunctionCall {
  GenerateSuggestedTopicsFunction() : super('generate_suggested_topics', isClientSide: true);

  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      name,
      'Generate 6 suggested topics with 6 wow-factor questions each based on user personalization',
      parameters: {
        'topics': Schema.array(
          description: '6 suggested topics derived from personalization data',
          items: Schema.object(
            properties: {
              'id': Schema.string(description: 'Unique topic ID'),
              'topic': Schema.string(description: 'Topic name/title'),
              'questions': Schema.array(
                description: '6 interesting wow-factor questions for this topic',
                items: Schema.object(
                  properties: {
                    'id': Schema.string(description: 'Unique question ID'),
                    'question': Schema.string(
                      description: 'An interesting wow-factor question that sparks curiosity',
                    ),
                  },
                ),
              ),
            },
          ),
        ),
      },
    );
  }

  @override
  Future<Map<String, dynamic>> handleCall(Map<String, dynamic> args) async {
    return {'action': 'generate_suggested_topics', 'topics': args['topics']};
  }
}
