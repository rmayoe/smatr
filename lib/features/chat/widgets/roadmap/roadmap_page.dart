part of 'roadmap_widgets.dart';

class RoadmapPage extends StatelessWidget {
  const RoadmapPage({
    super.key,
    required this.section,
    required this.sectionNumber,
    required this.totalSections,
  });

  final SectionRoadmapModel section;
  final int sectionNumber;
  final int totalSections;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              section.title,
              style: AppFonts.titleMedium(color: AppColors.text, fontWeight: semiBold),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 60),
          _SectionNumberCard(number: sectionNumber, totalSections: totalSections),
          const SizedBox(height: 40),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: _UnitsCard(units: section.roadmaps),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
