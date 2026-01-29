import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/features/chat/logic/personalization_cubit.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/constants.dart';

class PersonalizationScreen extends StatelessWidget {
  const PersonalizationScreen({super.key, required this.questions});

  final List<Map<String, dynamic>> questions;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PersonalizationCubit(questions: questions),
      child: const _PersonalizationContent(),
    );
  }
}

class _PersonalizationContent extends StatefulWidget {
  const _PersonalizationContent();

  @override
  State<_PersonalizationContent> createState() => _PersonalizationContentState();
}

class _PersonalizationContentState extends State<_PersonalizationContent> {
  final TextEditingController _customOptionController = TextEditingController();

  @override
  void dispose() {
    _customOptionController.dispose();
    super.dispose();
  }

  void _handleNext() {
    final cubit = context.read<PersonalizationCubit>();
    if (cubit.isLastQuestion) {
      _completePersonalization();
    } else {
      cubit.nextQuestion();
    }
  }

  void _completePersonalization() {
    final answers = context.read<PersonalizationCubit>().getCompletedAnswers();
    Navigator.of(context).pop(answers);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: BlocBuilder<PersonalizationCubit, PersonalizationState>(
          builder: (context, state) {
            return Column(
              children: [
                _PersonalizationHeader(
                  currentStep: state.currentQuestionIndex + 1,
                  totalSteps: state.totalQuestions,
                  onBack: () {
                    final cubit = context.read<PersonalizationCubit>();
                    if (state.currentQuestionIndex > 0) {
                      cubit.previousQuestion();
                    } else {
                      Navigator.of(context).maybePop();
                    }
                  },
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 40),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.circle, size: 24, color: Colors.grey.shade400),
                            const SizedBox(width: 8),
                            Icon(Icons.change_history, size: 24, color: Colors.grey.shade400),
                            const SizedBox(width: 8),
                            Icon(Icons.square, size: 24, color: Colors.grey.shade600),
                          ],
                        ),
                        const SizedBox(height: 40),
                        Text(
                          state.currentQuestionText,
                          style: AppFonts.titleMedium(color: AppColors.text, fontWeight: semiBold),
                          textAlign: TextAlign.center,
                        ),
                        if (state.isCurrentMultiSelect)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              'Select all that apply',
                              style: AppFonts.bodySmall(color: AppColors.text02),
                            ),
                          ),
                        const SizedBox(height: 32),
                        ...state.currentOptions.map(
                          (option) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _OptionPill(
                              text: option,
                              isSelected: state.currentSelectedAnswers.contains(option),
                              isMultiSelect: state.isCurrentMultiSelect,
                              onTap: () =>
                                  context.read<PersonalizationCubit>().selectOption(option),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        _NextButton(
                          enabled: state.currentSelectedAnswers.isNotEmpty,
                          isLast: context.read<PersonalizationCubit>().isLastQuestion,
                          onTap: _handleNext,
                        ),
                      ],
                    ),
                  ),
                ),
                _CustomOptionInput(
                  controller: _customOptionController,
                  onSend: () {
                    context.read<PersonalizationCubit>().addCustomOption(
                      _customOptionController.text,
                    );
                    _customOptionController.clear();
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PersonalizationHeader extends StatelessWidget {
  const _PersonalizationHeader({
    required this.currentStep,
    required this.totalSteps,
    required this.onBack,
  });

  final int currentStep;
  final int totalSteps;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          _BackButton(onTap: onBack),
          const SizedBox(width: 16),
          const Spacer(),
          SizedBox(width: 100, child: _ProgressBar(progress: currentStep / totalSteps)),
          const Spacer(),
          const SizedBox(width: 16),
          Text('$currentStep/$totalSteps', style: AppFonts.bodySmall(color: AppColors.text01)),
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: const Color(0xFFF7F7F7),
          shape: BoxShape.circle,
          border: Border.all(color: black015),
        ),
        child: Icon(Icons.arrow_back_ios_new, size: 13, color: AppColors.text04),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 6,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(3),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade400,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }
}

class _OptionPill extends StatelessWidget {
  const _OptionPill({
    required this.text,
    required this.isSelected,
    required this.onTap,
    this.isMultiSelect = false,
  });

  final String text;
  final bool isSelected;
  final bool isMultiSelect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.grey.shade100 : Colors.white,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: isSelected ? AppColors.text01 : Colors.grey.shade300),
        ),
        child: Row(
          children: [
            if (isMultiSelect) ...[
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isSelected ? AppColors.text : Colors.grey.shade400,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(6),
                  color: isSelected ? AppColors.text : Colors.transparent,
                ),
                child: isSelected
                    ? const Icon(Icons.check, size: 16, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Text(
                text,
                style: AppFonts.bodyMedium(color: AppColors.text03, fontWeight: medium),
                textAlign: isMultiSelect ? TextAlign.left : TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NextButton extends StatelessWidget {
  const _NextButton({required this.enabled, required this.isLast, required this.onTap});

  final bool enabled;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        decoration: BoxDecoration(
          color: enabled ? AppColors.text : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(32),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isLast ? 'Done' : 'Next',
              style: AppFonts.bodyMedium(color: Colors.white, fontWeight: medium),
            ),
            const SizedBox(width: 8),
            Icon(isLast ? Icons.check : Icons.arrow_forward, size: 18, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _CustomOptionInput extends StatelessWidget {
  const _CustomOptionInput({required this.controller, required this.onSend});

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(32),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: 'Type your own answer',
                  hintStyle: AppFonts.bodySmall(color: AppColors.text02),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.all(8),
                ),
                style: AppFonts.bodySmall(color: AppColors.text),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onSend,
              child: Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_upward, size: 16, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
