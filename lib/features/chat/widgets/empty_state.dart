part of '../screens/chat_screen.dart';

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.darkGray6,
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Icon(Icons.auto_awesome, size: 28, color: AppColors.white),
          ),
          const SizedBox(height: 24),
          const Text(
            'Hey there! 👋',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.darkGray6),
          ),
          const SizedBox(height: 8),
          const Text(
            'What skill would you like to improve on?',
            style: TextStyle(fontSize: 16, color: AppColors.darkGray7),
          ),
        ],
      ),
    );
  }
}
