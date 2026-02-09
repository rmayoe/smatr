part of '../screens/chat_screen.dart';

class _PlanPreview extends StatelessWidget {
  const _PlanPreview();

  @override
  Widget build(BuildContext context) {
    final draft = gi<DraftAgentService>().draft;

    if (draft == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightGrey9,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.darkGray6,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.description_outlined, color: AppColors.white, size: 16),
              ),
              const SizedBox(width: 10),
              const Text(
                'Agent Preview',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkGray6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            draft.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.darkGray6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            draft.preferredContent.isNotEmpty
                ? 'Interests: ${draft.preferredContent.join(", ")}'
                : 'No preferences yet',
            style: const TextStyle(fontSize: 14, color: AppColors.darkGray7),
          ),
        ],
      ),
    );
  }
}
