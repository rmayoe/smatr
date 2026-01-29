import 'package:flutter/services.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/base/base_gemini_service.dart';
import 'package:practae/shared/ai/functions/create_plan_function.dart';
import 'package:practae/shared/ai/functions/edit_roadmap_section_function.dart';
import 'package:practae/shared/ai/functions/preview_plan_function.dart';
import 'package:practae/shared/ai/functions/show_frequency_ui_function.dart';
import 'package:practae/shared/ai/functions/show_personalize_ui_function.dart';
import 'package:practae/shared/ai/functions/show_roadmap_prompt_ui_function.dart';
import 'package:practae/shared/ai/functions/show_roadmap_ui_function.dart';
import 'package:practae/shared/ai/functions/update_roadmap_function.dart';
import 'package:practae/shared/ai/functions/update_schedule_function.dart';
import 'package:practae/shared/ai/functions/update_title_function.dart';

/// AI service for managing learning plan creation chat
class PlanChatService extends BaseGeminiService {
  @override
  List<BaseFunctionCall> get functionDeclarations => [
    // Data functions (isClientSide: false) - return data to AI
    UpdateTitleFunction(),
    UpdateScheduleFunction(),
    UpdateRoadmapFunction(),
    EditRoadmapSectionFunction(),
    CreatePlanFunction(),

    // UI functions (isClientSide: true) - trigger client-side UI
    ShowFrequencyUIFunction(),
    ShowRoadmapPromptUIFunction(),
    ShowPersonalizeUIFunction(),
    PreviewPlanFunction(),
    ShowRoadmapUIFunction(),
  ];

  /// Initialize the plan chat service with system prompt
  Future<void> init() async {
    final systemPrompt = await rootBundle.loadString('assets/prompts/plan_chat_system.txt');

    await initialize(systemPromptText: systemPrompt, modelName: 'models/gemini-2.5-flash');
  }
}
