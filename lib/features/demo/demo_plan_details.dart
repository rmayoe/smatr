import 'package:flutter/material.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/constants.dart';

class DemoPlanDetails extends StatelessWidget {
  const DemoPlanDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _BackButton(),
              const SizedBox(height: 24),
              Text(
                'Stocks and willpower',
                style: AppFonts.titleLarge(color: AppColors.text, fontWeight: bold),
              ),
              const SizedBox(height: 16),
              const _Badge(),
              const SizedBox(height: 24),
              const _CardsRow(),
              const SizedBox(height: 28),
              Text(
                'AIM: Discover how the you can make investing work to your good, through the laws of making power',
                style: AppFonts.bodyLarge(color: AppColors.text03).copyWith(height: 1.6),
              ),
              const SizedBox(height: 24),
              const _LargePlaceholderCard(),
              const SizedBox(height: 36),
              const _Menu(),
            ],
          ),
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).maybePop(),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: const Color(0xFFF7F7F7),
          shape: BoxShape.circle,
          border: Border.all(color: black015),
        ),
        child: Icon(Icons.arrow_back_ios_new, size: 13, color: AppColors.text04),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        'Everyday @9pm',
        style: AppFonts.bodyMedium(color: AppColors.priorityGreen4, fontWeight: semiBold),
      ),
    );
  }
}

class _CardsRow extends StatelessWidget {
  const _CardsRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _MiniCard(child: const SizedBox.shrink())),
        const SizedBox(width: 16),
        Expanded(
          child: _MiniCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Notes', style: AppFonts.bodyLarge(color: AppColors.text04)),
                const SizedBox(height: 8),
                Text('View', style: AppFonts.bodySmall(color: AppColors.text01)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniCard extends StatelessWidget {
  const _MiniCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 320,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _LargePlaceholderCard extends StatelessWidget {
  const _LargePlaceholderCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        _MenuItem(icon: Icons.star_border, label: 'History'),
        SizedBox(height: 24),
        _MenuItem(icon: Icons.archive_outlined, label: 'Roadmap'),
        SizedBox(height: 24),
        _MenuItem(icon: Icons.edit_outlined, label: 'Edit plan'),
        SizedBox(height: 24),
        _MenuItem(icon: Icons.create_outlined, label: 'Edit practice view'),
        SizedBox(height: 24),
        _MenuItem(icon: Icons.delete_outline, label: 'Archive'),
      ],
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 28, color: AppColors.text03),
        const SizedBox(width: 18),
        Text(
          label,
          style: AppFonts.bodyLarge(color: AppColors.text03, fontWeight: medium),
        ),
      ],
    );
  }
}
