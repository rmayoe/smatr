import 'package:practae/constants/assets.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:flutter/material.dart';

class OnboardingBgBase extends StatelessWidget {
  const OnboardingBgBase({super.key});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final double screenHeight = MediaQuery.sizeOf(context).height;

    return Stack(
      children: [
        Positioned(
          top: 0,
          child: Image.asset(
            AppAssets.onboardingBG,
            fit: BoxFit.cover,
            width: screenWidth,
            height: screenHeight * 0.49,
          ),
        ),
        Positioned(
          top: screenHeight * 0.34,
          child: Container(
            width: screenWidth,
            height: screenHeight * 0.21,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.lightGrey6.withAlpha(25),
                  AppColors.white,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
