import 'package:flutter/material.dart';
import 'package:practae/shared/domain/models/section_model.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';

class SectionCard extends StatelessWidget {
  final SectionModel section;
  final int index;
  final bool isCompleted;
  final bool isSelected;
  final VoidCallback onTap;

  const SectionCard({
    super.key,
    required this.section,
    required this.index,
    required this.isCompleted,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 12),
        width: 160,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.coral.withOpacity(0.1) : AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.coral : AppColors.gray50,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: AppColors.coral.withOpacity(0.15),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status indicator row
            Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted ? AppColors.onlineGreen : AppColors.gray50,
                    border: Border.all(
                      color: isCompleted ? AppColors.onlineGreen : AppColors.darkGray7,
                      width: 1.5,
                    ),
                  ),
                  child: isCompleted
                      ? const Icon(Icons.check, color: AppColors.white, size: 14)
                      : Center(
                          child: Text(
                            '${index + 1}',
                            style: AppFonts.bodySmall(color: AppColors.darkGray7),
                          ),
                        ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Section ${index + 1}',
                    style: AppFonts.bodySmall(
                      color: isSelected ? AppColors.coral : AppColors.darkGray7,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Section title
            Expanded(
              child: Text(
                section.title,
                style: AppFonts.bodyMedium(
                  color: AppColors.darkGray6,
                ).copyWith(fontWeight: FontWeight.w600),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // View status
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  isCompleted ? Icons.check_circle_rounded : Icons.circle_outlined,
                  color: isCompleted ? AppColors.onlineGreen : AppColors.darkGray7,
                  size: 14,
                ),
                const SizedBox(width: 4),
                Text(
                  isCompleted ? 'Completed' : 'Not started',
                  style: AppFonts.bodySmall(
                    color: isCompleted ? AppColors.onlineGreen : AppColors.darkGray7,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
