import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/app_images.dart';

class DemoNewHome extends StatefulWidget {
  const DemoNewHome({super.key});

  @override
  State<DemoNewHome> createState() => _DemoNewHomeState();
}

class _DemoNewHomeState extends State<DemoNewHome> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: _PostCard()));
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 37,
              height: 37,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey.shade100,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Text(
                        'Investing guru',
                        style: AppFonts.bodyMedium().copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 7),
                      SvgPicture.asset(
                        AppImages.shutter,
                        colorFilter: ColorFilter.mode(Colors.grey.shade600, BlendMode.srcIn),
                      ),
                      const SizedBox(width: 7),
                      Text('3h', style: AppFonts.bodySmall(color: AppColors.text02)),
                    ],
                  ),
                  const SizedBox(height: 3),
                  RichText(
                    text: TextSpan(
                      style: AppFonts.bodySmall(color: AppColors.text01).copyWith(height: 1.6),
                      children: [
                        const TextSpan(
                          text:
                              'Power makes investing work to your good, through the laws of making power good, through ',
                        ),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '1/3',
                              style: AppFonts.bodyXS().copyWith(
                                fontWeight: FontWeight.w500,
                                height: 1,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _ActionButton(icon: AppImages.like, label: '10'),
                      const SizedBox(width: 24),
                      _ActionButton(icon: AppImages.comments, label: '3'),
                      const Spacer(),
                      _ActionButton(icon: AppImages.bookmark),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String icon;
  final String? label;

  const _ActionButton({required this.icon, this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SvgPicture.asset(
          icon,
          colorFilter: ColorFilter.mode(Colors.grey.shade700, BlendMode.srcIn),
        ),
        if (label != null) ...[
          const SizedBox(width: 6),
          Text(
            label!,
            style: AppFonts.bodySmall(
              color: AppColors.text01,
            ).copyWith(fontWeight: FontWeight.w500),
          ),
        ],
      ],
    );
  }
}
