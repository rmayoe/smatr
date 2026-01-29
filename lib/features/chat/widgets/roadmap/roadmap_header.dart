part of 'roadmap_widgets.dart';

class RoadmapHeader extends StatelessWidget {
  const RoadmapHeader({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.onBack,
  });

  final int currentStep;
  final int totalSteps;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          _BackButton(onTap: onBack),
          const SizedBox(width: 16),
          const Spacer(),
          SizedBox(
            width: 100,
            child: _ProgressBar(progress: totalSteps > 0 ? currentStep / totalSteps : 0),
          ),
          const Spacer(),
          const SizedBox(width: 16),
          Text(
            totalSteps > 0 ? '$currentStep/$totalSteps' : '0/0',
            style: AppFonts.bodySmall(color: AppColors.text01),
          ),
        ],
      ),
    );
  }
}
