part of '../screens/chat_screen.dart';

class _PersonalizeCard extends StatelessWidget {
  const _PersonalizeCard({required this.questions, required this.onTap});

  final List<Map<String, dynamic>> questions;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('open', style: AppFonts.bodySmall(color: AppColors.text01)),
                  const SizedBox(width: 8),
                  Icon(Icons.open_in_new, size: 16, color: AppColors.text01),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
