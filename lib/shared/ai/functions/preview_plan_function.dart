import 'package:firebase_ai/firebase_ai.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/enums/ui_function_type.dart';

/// Shows an expandable preview of the learning plan for user confirmation.
/// This is a UI function - triggers client-side UI (isClientSide: true).
class PreviewPlanFunction extends BaseFunctionCall {
  PreviewPlanFunction() : super(UIFunctionType.previewPlan.functionName, isClientSide: true);

  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      name,
      'Show an expandable preview of the learning plan with confirmation options',
      parameters: {
        'message': Schema.string(description: 'Message to show with the preview', nullable: true),
        'options': Schema.array(
          description: 'Confirmation options: e.g., ["Yes, create it", "No, let me adjust"]',
          items: Schema.string(),
        ),
      },
    );
  }

  @override
  Future<Map<String, dynamic>> handleCall(Map<String, dynamic> args) async {
    // UI functions don't process data - they trigger UI actions
    // The cubit will handle showing the actual preview UI
    return {'action': 'preview_plan', 'message': args['message'], 'options': args['options']};
  }
}
