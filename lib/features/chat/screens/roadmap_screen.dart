import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/features/chat/logic/plan_chat_cubit.dart';
import 'package:practae/features/chat/logic/roadmap_cubit.dart';
import 'package:practae/features/chat/widgets/roadmap/roadmap_widgets.dart';

class RoadmapScreen extends StatefulWidget {
  const RoadmapScreen({super.key});

  @override
  State<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends State<RoadmapScreen> {
  final TextEditingController _inputController = TextEditingController();
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    context.read<RoadmapCubit>().loadFromDraft();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _handleChatInput() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;

    final roadmapState = context.read<RoadmapCubit>().state;
    final currentIndex = roadmapState.currentSectionIndex;
    final section = roadmapState.sections[currentIndex];

    // Format message with section context for AI to use edit_roadmap_section
    final contextMessage = '[EDITING_SECTION:$currentIndex|${section.title}] $text';

    // Send to PlanChatCubit for AI processing
    context.read<PlanChatCubit>().sendRoadmapEditRequest(contextMessage, currentIndex);
    _inputController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PlanChatCubit, PlanChatState>(
      listenWhen: (previous, current) =>
          current.roadmapSectionEdited != null &&
          previous.roadmapSectionEdited != current.roadmapSectionEdited,
      listener: (context, chatState) {
        // Refresh roadmap from draft when a section is edited
        context.read<RoadmapCubit>().refreshFromDraft();
      },
      child: BlocBuilder<RoadmapCubit, RoadmapState>(
        builder: (context, state) {
          if (state.sections.isEmpty) {
            return Scaffold(
              backgroundColor: Colors.white,
              body: SafeArea(
                child: Column(
                  children: [
                    RoadmapHeader(
                      currentStep: 0,
                      totalSteps: 0,
                      onBack: () => Navigator.of(context).pop(),
                    ),
                    const Expanded(child: Center(child: Text('No roadmap available'))),
                  ],
                ),
              ),
            );
          }

          return Scaffold(
            backgroundColor: Colors.white,
            body: SafeArea(
              child: Column(
                children: [
                  RoadmapHeader(
                    currentStep: state.currentSectionIndex + 1,
                    totalSteps: state.sections.length,
                    onBack: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: state.sections.length,
                      onPageChanged: (index) {
                        context.read<RoadmapCubit>().setCurrentSection(index);
                      },
                      itemBuilder: (context, index) {
                        final section = state.sections[index];
                        return RoadmapPage(
                          section: section,
                          sectionNumber: index + 1,
                          totalSections: state.sections.length,
                        );
                      },
                    ),
                  ),
                  PageIndicators(
                    currentPage: state.currentSectionIndex,
                    totalPages: state.sections.length,
                  ),
                  RoadmapInput(controller: _inputController, onSend: _handleChatInput),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
