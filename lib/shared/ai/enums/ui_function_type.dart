/// Enum for UI function types used in AI function calls.
/// These functions trigger UI actions (isClientSide: true) and don't return data to AI.
enum UIFunctionType {
  showFrequencyUI('show_frequency_ui'),
  showRoadmapPromptUI('show_roadmap_prompt_ui'),
  showPersonalizeUI('show_personalize_ui'),
  previewPlan('preview_plan'),
  showRoadmapUI('show_roadmap_ui');

  const UIFunctionType(this.functionName);

  /// The function name used in FunctionDeclaration and function call responses
  final String functionName;

  /// Get UIFunctionType from function name string
  static UIFunctionType? fromName(String name) {
    for (final type in values) {
      if (type.functionName == name) {
        return type;
      }
    }
    return null;
  }
}
