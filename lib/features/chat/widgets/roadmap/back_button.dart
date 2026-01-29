part of 'roadmap_widgets.dart';

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: const Color(0xFFF7F7F7),
          shape: BoxShape.circle,
          border: Border.all(color: black015),
        ),
        child: const Icon(Icons.arrow_back_ios_new, size: 13, color: AppColors.text04),
      ),
    );
  }
}
