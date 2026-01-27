import 'package:flutter/material.dart';
import 'package:practae/shared/domain/models/section_model.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';

class SectionDetailView extends StatelessWidget {
  final SectionModel section;
  final VoidCallback onComplete;
  final bool isCompleted;

  const SectionDetailView({
    super.key,
    required this.section,
    required this.onComplete,
    required this.isCompleted,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section title
          Text(section.title, style: AppFonts.titleMedium(color: AppColors.darkGray6)),
          const SizedBox(height: 8),

          // Section description
          if (section.description.isNotEmpty) ...[
            Text(
              section.description,
              style: AppFonts.bodyMedium(
                color: AppColors.darkGray7,
              ).copyWith(fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 16),
          ],

          // Divider
          Container(
            height: 3,
            width: 50,
            decoration: BoxDecoration(
              color: AppColors.coral,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // Section content
          Text(
            section.content,
            style: AppFonts.bodyLarge(color: AppColors.darkGray7).copyWith(height: 1.7),
          ),
          const SizedBox(height: 32),

          // Mark complete button
          if (!isCompleted)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onComplete,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.coral,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_rounded, size: 20),
                    const SizedBox(width: 8),
                    Text('Mark as Complete', style: AppFonts.bodyLarge(color: AppColors.white)),
                  ],
                ),
              ),
            )
          else
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.onlineGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.onlineGreen, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle_rounded, color: AppColors.onlineGreen, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Section Completed',
                      style: AppFonts.bodyLarge(color: AppColors.onlineGreen),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
