import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:practae/features/agent/logic/agent_creation_cubit.dart';
import 'package:practae/features/agent/widgets/agent_creation_widgets.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/app_images.dart';
import 'package:practae/shared/utils/constants.dart';

class AgentOptionsScreen extends StatefulWidget {
  const AgentOptionsScreen({super.key});

  @override
  State<AgentOptionsScreen> createState() => _AgentOptionsScreenState();
}

class _AgentOptionsScreenState extends State<AgentOptionsScreen> {
  final TextEditingController _optionController = TextEditingController();

  @override
  void dispose() {
    _optionController.dispose();
    super.dispose();
  }

  void _addOption() {
    if (_optionController.text.trim().isEmpty) return;
    context.read<AgentCreationCubit>().addCustomOption(_optionController.text);
    _optionController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AgentCreationCubit, AgentCreationState>(
      builder: (context, state) {
        // Calculate progress: currentQuestionIndex + 1 out of totalQuestions + 1 (for ready screen)
        final totalSteps = state.totalQuestions + 1; // +1 for ready screen
        final currentProgress = state.currentQuestionIndex + 1;
        final progress = currentProgress / totalSteps;

        return Scaffold(
          backgroundColor: agentCreationBackgroundColor,
          body: SafeArea(
            child: Column(
              children: [
                AgentCreationHeader(
                  progress: progress,
                  currentStep: state.currentQuestionIndex + 1,
                  totalSteps: state.totalQuestions,
                  onClose: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 27),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        SvgPicture.asset(AppImages.squid),
                        const SizedBox(height: 16),
                        AgentCreationQuestionBox(text: state.currentQuestionText),
                        if (state.isCurrentMultiSelect)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              'Select all that apply',
                              style: AppFonts.bodySmall(color: AppColors.text02),
                            ),
                          ),
                        const SizedBox(height: 23),
                        Expanded(
                          child: ListView.builder(
                            itemCount: state.currentOptions.length,
                            itemBuilder: (context, index) => Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _OptionPill(
                                text: state.currentOptions[index],
                                isSelected: state.selectedOptions.contains(index),
                                onTap: () => context.read<AgentCreationCubit>().toggleOption(index),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedNextButton(
                  isVisible: state.selectedOptions.isNotEmpty,
                  onTap: () => context.read<AgentCreationCubit>().nextStep(),
                  label: context.read<AgentCreationCubit>().isLastQuestion ? 'Done' : 'Next',
                  icon: context.read<AgentCreationCubit>().isLastQuestion
                      ? Icons.check
                      : Icons.arrow_forward,
                ),
                AgentCreationInput(
                  controller: _optionController,
                  onSend: _addOption,
                  hintText: 'Type more options',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OptionPill extends StatelessWidget {
  const _OptionPill({required this.text, required this.isSelected, required this.onTap});

  final String text;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.purple : Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: isSelected ? AppColors.purple : Colors.grey.shade400,
                  width: 1.5,
                ),
              ),
              child: isSelected ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                text,
                style: AppFonts.bodyMedium(color: AppColors.text03, fontWeight: medium),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
