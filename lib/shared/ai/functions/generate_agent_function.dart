import 'package:firebase_ai/firebase_ai.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';

/// Function call for generating agent data
class GenerateAgentFunction extends BaseFunctionCall {
  GenerateAgentFunction() : super('generate_agent', isClientSide: true);

  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      name,
      'Generate agent name, title, and personalization questions for a topic',
      parameters: {
        'agentName': Schema.string(description: 'Creative social media username'),
        'agentTitle': Schema.string(
          description: 'Short title/tagline describing what the agent does (max 10 words)',
        ),
        'questions': Schema.array(
          description: '6- 10 personalization questions with options to customize content',
          items: Schema.object(
            properties: {
              'questionText': Schema.string(description: 'The question text'),
              'options': Schema.array(description: '4-5 answer options', items: Schema.string()),
              'isMultiSelect': Schema.boolean(
                description: 'Whether multiple options can be selected',
                nullable: true,
              ),
            },
          ),
        ),
      },
    );
  }

  @override
  Future<Map<String, dynamic>> handleCall(Map<String, dynamic> args) async {
    // Client-side function - returns data for UI to handle
    return {
      'action': 'generate_agent',
      'agentName': args['agentName'],
      'agentTitle': args['agentTitle'],
      'questions': args['questions'],
    };
  }
}
