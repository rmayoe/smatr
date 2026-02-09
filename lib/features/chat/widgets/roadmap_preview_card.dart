import 'package:flutter/material.dart';
import 'package:practae/di.dart';
import 'package:practae/features/agent/services/draft_agent_service.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/constants.dart';

/// Preview card for agent preferences (deprecated roadmap concept)
class RoadmapPreviewCard extends StatelessWidget {
  const RoadmapPreviewCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final draft = gi<DraftAgentService>().draft;
    // Agents don't have roadmaps - return empty
    if (draft == null || draft.preferredContent.isEmpty) {
      return const SizedBox.shrink();
    }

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
                  child: const Icon(Icons.auto_awesome_outlined, color: AppColors.coral, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Agent Preferences',
                        style: AppFonts.bodyMedium(color: AppColors.text, fontWeight: semiBold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${draft.preferredContent.length} topics selected',
                        style: AppFonts.bodyXS(color: AppColors.text03),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.text03),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: draft.preferredContent
                  .take(5)
                  .map(
                    (content) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.gray50.withValues(alpha: 0.3)),
                      ),
                      child: Text(content, style: AppFonts.bodySmall(color: AppColors.text02)),
                    ),
                  )
                  .toList(),
            ),
            if (draft.preferredContent.length > 5)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '+${draft.preferredContent.length - 5} more',
                  style: AppFonts.bodyXS(color: AppColors.text04),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
