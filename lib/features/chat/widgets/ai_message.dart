part of '../screens/chat_screen.dart';

class _AIMessage extends StatelessWidget {
  const _AIMessage({required this.message});

  final ChatMessageModel message;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: AppFonts.bodyMedium(
                fontWeight: medium,
                color: AppColors.text04,
              ).copyWith(height: 1.5, letterSpacing: 0.1),
            ),
            if (message.options != null && message.options!.isNotEmpty) ...[
              const SizedBox(height: 16),
              FractionallySizedBox(
                widthFactor: 0.86,
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ...message.options!.map(
                      (option) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _OptionButton(
                          text: option,
                          onTap: () => context.read<PlanChatCubit>().handleOptionSelected(option),
                        ),
                      ),
                    ),
                    Text('or type below', style: AppFonts.bodySmall(color: AppColors.text02)),
                  ],
                ),
              ),
            ],
            if (message.showPreview) ...[
              const SizedBox(height: 16),
              FractionallySizedBox(
                widthFactor: 0.86,
                alignment: Alignment.centerLeft,
                child: const _PlanPreview(),
              ),
            ],
            if (message.showPersonalizeCard &&
                message.personalizeQuestions != null &&
                message.personalizeQuestions!.isNotEmpty) ...[
              const SizedBox(height: 16),
              FractionallySizedBox(
                widthFactor: 0.86,
                alignment: Alignment.centerLeft,
                child: _PersonalizeCard(
                  questions: message.personalizeQuestions!,
                  onTap: () => _openPersonalizationScreen(context, message.personalizeQuestions!),
                  onSkip: () => context.read<PlanChatCubit>().handlePersonalizationSkipped(),
                ),
              ),
            ],
            if (message.showRoadmapPreview) ...[
              const SizedBox(height: 16),
              FractionallySizedBox(
                widthFactor: 0.86,
                alignment: Alignment.centerLeft,
                child: RoadmapPreviewCard(onTap: () => _openRoadmapScreen(context)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _openPersonalizationScreen(
    BuildContext context,
    List<Map<String, dynamic>> questions,
  ) async {
    final result = await Navigator.of(context).push<List<PersonalizeDataModel>>(
      MaterialPageRoute(builder: (_) => PersonalizationScreen(questions: questions)),
    );

    if (result != null && context.mounted) {
      context.read<PlanChatCubit>().handlePersonalizationComplete(result);
    }
  }

  void _openRoadmapScreen(BuildContext context) {
    final planChatCubit = context.read<PlanChatCubit>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => RoadmapCubit()),
            BlocProvider.value(value: planChatCubit),
          ],
          child: const RoadmapScreen(),
        ),
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({required this.text, this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Text(
          text,
          style: AppFonts.bodyMedium(color: AppColors.text, fontWeight: medium),
        ),
      ),
    );
  }
}
