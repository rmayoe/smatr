import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:practae/routing/routes/route.dart';
import 'package:practae/shared/utils/app_colors.dart';

class PlanSection extends StatelessWidget {
  const PlanSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildListDelegate([
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: PlanCard(
            id: '1',
            title: 'Basic Plan',
            subtitle: 'Everyday',
            onTap: () => context.push(AppRoute.planDetail.route(id: '1')),
          ),
        ),

        const SizedBox(height: 12),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: PlanCard(
            id: '2',
            title: 'Advanced Plan',
            subtitle: 'Weekly',
            onTap: () => context.push(AppRoute.planDetail.route(id: '2')),
          ),
        ),
      ]),
    );
  }
}

// Plan Card Widget
class PlanCard extends StatelessWidget {
  final String id;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const PlanCard({
    super.key,
    required this.id,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.gray50, width: 1),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.03),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkGray6,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.darkGray7,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.lightGrey7,
                border: Border.all(color: AppColors.gray50, width: 1),
              ),
              child: Icon(
                Icons.chevron_right_rounded,
                color: AppColors.darkGray7,
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
