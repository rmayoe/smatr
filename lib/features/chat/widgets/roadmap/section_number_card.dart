part of 'roadmap_widgets.dart';

class _SectionNumberCard extends StatelessWidget {
  const _SectionNumberCard({required this.number, required this.totalSections});

  final int number;
  final int totalSections;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 60,
          height: 4,
          decoration: BoxDecoration(
            color: number > 1 ? Colors.grey.shade300 : Colors.transparent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Container(
          width: 80,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade400, width: 2),
          ),
          alignment: Alignment.center,
          child: Text(
            '$number',
            style: AppFonts.titleLarge(color: AppColors.text, fontWeight: semiBold),
          ),
        ),
        Container(
          width: 60,
          height: 4,
          decoration: BoxDecoration(
            color: number < totalSections ? Colors.grey.shade300 : Colors.transparent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }
}
