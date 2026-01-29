import 'package:flutter/material.dart';
import 'package:practae/di.dart';
import 'package:practae/features/plan/services/draft_plan_service.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/constants.dart';

class RoadmapPreviewCard extends StatelessWidget {
  const RoadmapPreviewCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final draft = gi<DraftPlanService>().draft;
    if (draft == null || draft.roadmap.isEmpty) return const SizedBox.shrink();

    final totalUnits = draft.roadmap.fold(0, (sum, s) => sum + s.roadmaps.length);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.lightGrey9,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: black015),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.coral.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.route_outlined, color: AppColors.coral, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Learning Roadmap',
                        style: AppFonts.bodyMedium(color: AppColors.text, fontWeight: semiBold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${draft.roadmap.length} sections • $totalUnits units',
                        style: AppFonts.bodyXS(color: AppColors.text03),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.text03),
              ],
            ),
            const SizedBox(height: 12),
            ...draft.roadmap
                .take(3)
                .map(
                  (section) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppColors.text03,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            section.title,
                            style: AppFonts.bodySmall(color: AppColors.text02),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '${section.roadmaps.length} units',
                          style: AppFonts.bodyXS(color: AppColors.text04),
                        ),
                      ],
                    ),
                  ),
                ),
            if (draft.roadmap.length > 3)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '+${draft.roadmap.length - 3} more sections',
                  style: AppFonts.bodyXS(color: AppColors.text04),
                ),
              ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                'Tap to view & edit',
                style: AppFonts.bodyXS(color: AppColors.coral, fontWeight: medium),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
