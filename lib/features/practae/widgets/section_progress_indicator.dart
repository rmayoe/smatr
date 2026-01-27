import 'package:flutter/material.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';

class SectionProgressIndicator extends StatelessWidget {
  final int total;
  final int completed;

  const SectionProgressIndicator({super.key, required this.total, required this.completed});

  @override
  Widget build(BuildContext context) {
    final progress = total > 0 ? completed / total : 0.0;
    final isComplete = completed >= total && total > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Progress', style: AppFonts.bodyMedium(color: AppColors.darkGray6)),
            Row(
              children: [
                if (isComplete)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Icon(Icons.check_circle_rounded, color: AppColors.onlineGreen, size: 16),
                  ),
                Text(
                  '$completed / $total sections',
                  style: AppFonts.bodySmall(
                    color: isComplete ? AppColors.onlineGreen : AppColors.darkGray7,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: AppColors.gray50,
            valueColor: AlwaysStoppedAnimation<Color>(
              isComplete ? AppColors.onlineGreen : AppColors.coral,
            ),
          ),
        ),
      ],
    );
  }
}
