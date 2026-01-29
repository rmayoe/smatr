import 'package:firebase_ai/firebase_ai.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/enums/ui_function_type.dart';

/// Triggers the roadmap editor UI for user to view and edit the roadmap.
/// This is a UI function - triggers client-side UI (isClientSide: true).
class ShowRoadmapUIFunction extends BaseFunctionCall {
  ShowRoadmapUIFunction() : super(UIFunctionType.showRoadmapUI.functionName, isClientSide: true);

  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      name,
      'Show the roadmap editor UI where users can view and edit sections and units',
      parameters: {},
    );
  }

  @override
  Future<Map<String, dynamic>> handleCall(Map<String, dynamic> args) async {
    return {'action': 'show_roadmap_ui'};
  }
}
