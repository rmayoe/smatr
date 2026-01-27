part of '../screens/chat_screen.dart';

class _PlanPreview extends StatelessWidget {
  const _PlanPreview();

  @override
  Widget build(BuildContext context) {
    final draft = gi<DraftPlanService>().draft;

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
                'Plan Preview',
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
          Text(draft.viewSummary, style: const TextStyle(fontSize: 14, color: AppColors.darkGray7)),
          if (draft.roadmap.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '${draft.roadmap.length} sections',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.darkGray7,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
