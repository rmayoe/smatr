import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/features/practae/blocs/practae_content_cubit/practae_content_cubit.dart';
import 'package:practae/features/practae/widgets/section_card.dart';
import 'package:practae/features/practae/widgets/section_detail_view.dart';
import 'package:practae/features/practae/widgets/section_progress_indicator.dart';
import 'package:practae/shared/domain/models/content_data.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';

class SectionContentView extends StatelessWidget {
  final SectionContentData sections;

  const SectionContentView({super.key, required this.sections});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PractaeContentCubit, PractaeContentState>(
      builder: (context, state) {
        final completedCount = state.completedSectionIds.length;
        final totalCount = sections.sections.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress indicator
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: SectionProgressIndicator(total: totalCount, completed: completedCount),
            ),

            // Section label
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Text('Sections', style: AppFonts.bodyLarge(color: AppColors.darkGray6)),
            ),

            // Horizontal scrollable section list
            SizedBox(
              height: 140,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: sections.sections.length,
                itemBuilder: (context, index) {
                  final section = sections.sections[index];
                  final isCompleted = state.completedSectionIds.contains(section.id);
                  final isSelected = index == state.currentSectionIndex;

                  return SectionCard(
                    section: section,
                    index: index,
                    isCompleted: isCompleted,
                    isSelected: isSelected,
                    onTap: () {
                      context.read<PractaeContentCubit>().selectSection(index);
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // Divider
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Divider(color: AppColors.gray50, thickness: 1),
            ),

            // Current section content expanded below
            Expanded(
              child: state.currentSection != null
                  ? SectionDetailView(
                      section: state.currentSection!,
                      onComplete: () {
                        context.read<PractaeContentCubit>().markSectionCompleted(
                          state.currentSection!.id,
                        );
                      },
                      isCompleted: state.completedSectionIds.contains(state.currentSection!.id),
                    )
                  : Center(
                      child: Text(
                        'Select a section to view',
                        style: AppFonts.bodyMedium(color: AppColors.darkGray7),
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}
