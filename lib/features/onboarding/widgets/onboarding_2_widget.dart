import 'package:practae/constants/assets.dart';
import 'package:flutter/material.dart';

class Onboarding2Widget extends StatelessWidget {
  const Onboarding2Widget({super.key});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final double screenHeight = MediaQuery.sizeOf(context).height;

    return Stack(
      children: [
        Positioned(
          top: screenHeight * 0.087,
          child: SizedBox(
            width: screenWidth,
            child: Align(
              alignment: Alignment.center,
              child: Image.asset(
                AppAssets.onboardingPic,
                height: screenHeight * 0.46,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
