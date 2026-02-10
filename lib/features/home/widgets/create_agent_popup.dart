import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:practae/routing/routes/route.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';

class CreateAgentPopup extends StatelessWidget {
  const CreateAgentPopup({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => const CreateAgentPopup(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.purple.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome, color: AppColors.purple, size: 30),
            ),
            const SizedBox(height: 16),
            // Title
            Text(
              'While your agents are loading...',
              style: AppFonts.bodyMedium(
                color: AppColors.text,
              ).copyWith(fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            // Subtitle
            Text(
              'Create your first custom agent',
              style: AppFonts.bodySmall(color: AppColors.text01),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            // Action button
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  context.push(AppRoute.agentCreation.route());
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.purple,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(
                  'Create Agent',
                  style: AppFonts.bodySmall(
                    color: AppColors.white,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Skip button
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Maybe Later', style: AppFonts.bodySmall(color: AppColors.text01)),
            ),
          ],
        ),
      ),
    );
  }
}
