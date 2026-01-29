part of '../screens/chat_screen.dart';

class _PersonalizeCard extends StatelessWidget {
  const _PersonalizeCard({
    required this.questions,
    required this.onTap,
    required this.onSkip,
  });

  final List<Map<String, dynamic>> questions;
  final VoidCallback onTap;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Personalize', style: AppFonts.bodySmall(color: AppColors.text02)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.circle, size: 24, color: Colors.grey.shade400),
              const SizedBox(width: 8),
              Icon(Icons.change_history, size: 24, color: Colors.grey.shade400),
              const SizedBox(width: 8),
              Icon(Icons.square, size: 24, color: Colors.grey.shade600),
            ],
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'Customize your learning experience',
              style: AppFonts.bodySmall(color: AppColors.text02),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: onSkip,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Center(
                      child: Text(
                        'Skip',
                        style: AppFonts.bodySmall(color: AppColors.text02, fontWeight: medium),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: onTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.text,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Open',
                          style: AppFonts.bodySmall(color: Colors.white, fontWeight: medium),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.open_in_new, size: 14, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
