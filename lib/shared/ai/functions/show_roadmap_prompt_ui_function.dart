import 'package:firebase_ai/firebase_ai.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/enums/ui_function_type.dart';

/// Triggers the roadmap prompt UI for user to decide about roadmap creation.
/// This is a UI function - triggers client-side UI (isClientSide: true).
class ShowRoadmapPromptUIFunction extends BaseFunctionCall {
  ShowRoadmapPromptUIFunction()
    : super(UIFunctionType.showRoadmapPromptUI.functionName, isClientSide: true);

  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      name,
      'Show options for the user to decide whether they want a structured roadmap or random daily content',
      parameters: {
        'options': Schema.array(
          description:
              'Options to show: e.g., ["Yes, create a roadmap", "No, just give me random content"]',
          items: Schema.string(),
        ),
      },
    );
  }

  @override
  Future<Map<String, dynamic>> handleCall(Map<String, dynamic> args) async {
    // UI functions don't process data - they trigger UI actions
    // The cubit will handle showing the actual UI
    return {'action': 'show_roadmap_prompt_ui', 'options': args['options']};
  }
}
