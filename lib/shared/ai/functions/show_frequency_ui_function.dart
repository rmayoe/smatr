import 'package:firebase_ai/firebase_ai.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/enums/ui_function_type.dart';

/// Triggers the frequency picker UI for schedule selection.
/// This is a UI function - triggers client-side UI (isClientSide: true).
class ShowFrequencyUIFunction extends BaseFunctionCall {
  ShowFrequencyUIFunction()
    : super(UIFunctionType.showFrequencyUI.functionName, isClientSide: true);

  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      name,
      'Show the frequency picker UI for the user to select their learning schedule',
      parameters: {
        'prompt': Schema.string(
          description: 'Optional prompt message to display above the frequency picker',
          nullable: true,
        ),
      },
    );
  }

  @override
  Future<Map<String, dynamic>> handleCall(Map<String, dynamic> args) async {
    // UI functions don't process data - they trigger UI actions
    // The cubit will handle showing the actual UI
    return {'action': 'show_frequency_ui', 'prompt': args['prompt']};
  }
}
