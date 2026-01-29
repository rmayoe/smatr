part of 'roadmap_widgets.dart';

class _UnitsCard extends StatelessWidget {
  const _UnitsCard({required this.units});

  final List<RoadmapModel> units;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Units',
            style: AppFonts.bodyMedium(color: AppColors.text, fontWeight: semiBold),
          ),
          const SizedBox(height: 16),
          ...units.map(
            (unit) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('•  ', style: AppFonts.bodyMedium(color: AppColors.text03)),
                  Expanded(
                    child: Text(
                      unit.title,
                      style: AppFonts.bodyMedium(color: AppColors.text03, fontWeight: medium),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
