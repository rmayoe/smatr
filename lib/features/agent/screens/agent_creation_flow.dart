import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/features/agent/logic/agent_creation_cubit.dart';
import 'package:practae/features/agent/screens/agent_options_screen.dart';
import 'package:practae/features/agent/screens/agent_persona_screen.dart';
import 'package:practae/features/agent/screens/agent_start_screen.dart';
import 'package:practae/shared/ai/services/agent_creation_service.dart';
import 'package:practae/shared/ai/services/agent_persona_service.dart';
import 'package:practae/shared/ai/services/suggested_topics_service.dart';

/// Main flow coordinator for agent creation personalisation
class AgentCreationFlow extends StatelessWidget {
  const AgentCreationFlow({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AgentCreationCubit(
        AgentCreationService(),
        AgentPersonaService(),
        SuggestedTopicsService(),
      )..initialize(),
      child: const _AgentCreationFlowContent(),
    );
  }
}

class _AgentCreationFlowContent extends StatelessWidget {
  const _AgentCreationFlowContent();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AgentCreationCubit, AgentCreationState>(
      buildWhen: (previous, current) => previous.currentStep != current.currentStep,
      builder: (context, state) {
        // Step 0: Start screen (topic input)
        if (state.currentStep == 0) {
          return const AgentStartScreen();
        }

        // Steps 1 to N: Question screens (number of questions is dynamic)
        // Persona screen is after all questions are answered
        if (state.currentStep > state.questions.length) {
          return const AgentPersonaScreen();
        }

        // Otherwise show options screen for current question
        return const AgentOptionsScreen();
      },
    );
  }
}
