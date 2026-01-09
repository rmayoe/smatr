import 'package:practae/constants/assets.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class Onboarding1Widget extends StatelessWidget {
  const Onboarding1Widget({super.key});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final double screenHeight = MediaQuery.sizeOf(context).height;

    return Stack(
      children: [
        Positioned(
          top: screenHeight * 0.073,
          left: screenWidth * 0.076,
          child: SvgPicture.asset(AppAssets.yourPersonalSpace),
        ),
        Positioned(
          top: screenHeight * 0.11,
          left: screenWidth * 0.34,
          child: SvgPicture.asset(AppAssets.squigglyArrow),
        ),
        Positioned(
          top: screenHeight * 0.15,
          child: SizedBox(
            width: screenWidth,
            child: Align(
              alignment: Alignment.center,
              child: SvgPicture.asset(
                AppAssets.onboardingCards,
                width: screenWidth * 0.63,
                height: screenHeight * 0.31,
              ),
            ),
          ),
        ),
        Positioned(
          top: screenHeight * 0.5,
          child: SizedBox(
            width: screenWidth,
            child: Align(
              alignment: Alignment.center,
              child: Container(
                height: 45,
                width: 180,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.white.withAlpha(240),
                  borderRadius: BorderRadius.circular(22.5),
                  border: Border.all(
                    width: 0.78,
                    color: AppColors.borderBlack.withAlpha(10),
                  ),
                  boxShadow: [
                    BoxShadow(
                      offset: const Offset(0, 1.55),
                      color: AppColors.black.withAlpha(13),
                      spreadRadius: 1.55,
                      blurRadius: 7.53,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 20),
                    SvgPicture.asset(
                      AppAssets.noteIcon,
                      height: 15,
                      width: 15,
                      colorFilter: const ColorFilter.mode(
                        AppColors.darkGray5,
                        BlendMode.srcATop,
                      ),
                    ),
                    const SizedBox(width: 17),
                    const Text(
                      'Add Context...',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.darkGray5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
