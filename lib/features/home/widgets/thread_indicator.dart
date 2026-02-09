import 'package:flutter/material.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';

/// Thread indicator showing current/total format (e.g., "1/3")
class ThreadIndicator extends StatelessWidget {
  final int current;
  final int total;

  const ThreadIndicator({required this.current, required this.total, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$current/$total',
        style: AppFonts.bodyXS().copyWith(fontWeight: FontWeight.w500, color: AppColors.text02),
      ),
    );
  }
}
