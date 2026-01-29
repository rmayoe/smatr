import 'package:firebase_ai/firebase_ai.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/enums/ui_function_type.dart';

/// Triggers the personalization UI for user to customize their learning experience.
/// This is a UI function - triggers client-side UI (isClientSide: true).
class ShowPersonalizeUIFunction extends BaseFunctionCall {
  ShowPersonalizeUIFunction()
    : super(UIFunctionType.showPersonalizeUI.functionName, isClientSide: true);

  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      name,
      'Show personalization UI with questions for the user to customize their learning experience',
      parameters: {
        'prompt': Schema.string(
          description: 'Message to show above the personalization card',
          nullable: true,
        ),
        'questions': Schema.array(
          description:
              'Array of personalization questions with options (4-6 questions). '
              'MUST include: Prior Knowledge question and Accountability Preference question.',
          items: Schema.object(
            properties: {
              'question': Schema.string(description: 'The question text'),
              'options': Schema.array(
                description: 'Concise answer options (3-5 options, 2-5 words each)',
                items: Schema.string(),
              ),
              'multiSelect': Schema.boolean(
                description:
                    'Whether multiple options can be selected. '
                    'Set to true for questions like "How do you learn best?" where multiple answers make sense.',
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
    // UI functions don't process data - they trigger UI actions
    // The cubit will handle showing the actual UI
    return {
      'action': 'show_personalize_ui',
      'prompt': args['prompt'],
      'questions': args['questions'],
    };
  }
}
