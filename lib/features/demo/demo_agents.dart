import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/app_images.dart';

class DemoAgents extends StatefulWidget {
  const DemoAgents({super.key});

  @override
  State<DemoAgents> createState() => _DemoAgentsState();
}

class _DemoAgentsState extends State<DemoAgents> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(padding: const EdgeInsets.all(16.0), child: _AgentCard()),
      ),
    );
  }
}

class _AgentCard extends StatelessWidget {
  const _AgentCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 21, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.grey.shade100,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SvgPicture.asset(
                      AppImages.user,
                      width: 12,
                      colorFilter: ColorFilter.mode(Colors.black, BlendMode.srcIn),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Oswald Arb',
                      style: AppFonts.bodyMedium().copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: SvgPicture.asset(
                        AppImages.info,
                        width: 16,
                        height: 16,
                        colorFilter: ColorFilter.mode(Colors.grey.shade500, BlendMode.srcIn),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Discover how the you can make investing work to your good, through',
                        style: AppFonts.bodySmall(color: AppColors.text02).copyWith(height: 1.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset(
                          AppImages.edit,
                          width: 14,
                          colorFilter: ColorFilter.mode(Colors.grey.shade700, BlendMode.srcIn),
                        ),
                        const SizedBox(width: 6),
                        Text('50 post', style: AppFonts.bodySmall(color: AppColors.text01)),
                      ],
                    ),
                    const SizedBox(width: 24),
                    Row(
                      children: [
                        SvgPicture.asset(
                          AppImages.stats,
                          width: 14,
                          colorFilter: ColorFilter.mode(Colors.grey.shade700, BlendMode.srcIn),
                        ),
                        const SizedBox(width: 6),
                        Text('30% impression', style: AppFonts.bodySmall(color: AppColors.text01)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
