import 'package:practae/constants/assets.dart';
import 'package:practae/features/onboarding/widgets/onboarding_1_widget.dart';
import 'package:practae/features/onboarding/widgets/onboarding_2_widget.dart';
import 'package:practae/features/onboarding/widgets/onboarding_bg_base.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      lowerBound: 0,
      upperBound: 1,
      duration: const Duration(milliseconds: 150),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  final String mainText1 = 'Discover Your Personal AI Agents';
  final String subText1 = 'Create intelligent agents that curate content\njust for you';

  final String mainText2 = 'Learn & Grow with AI';
  final String subText2 = 'Get personalized feeds, insights, and content\ntailored to your interests';

  bool onScreen1 = true;

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final double screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        children: [
          const OnboardingBgBase(),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(-_controller.value * screenWidth, 0),
                child: const Onboarding1Widget(),
              );
            },
          ),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(-(_controller.value - 1) * screenWidth, 0),
                child: const Onboarding2Widget(),
              );
            },
          ),
          if (onScreen1 == false)
            Positioned(
              top: 40,
              left: 10,
              child: IconButton(
                onPressed: _onBackPressed,
                style: const ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll(AppColors.transparent),
                ),
                icon: const Icon(Icons.arrow_back, color: AppColors.darkGray6),
              ),
            ),
          Positioned(
            top: screenHeight * 0.65,
            child: SizedBox(
              width: screenWidth,
              child: Align(
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      onScreen1 ? mainText1 : mainText2,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppColors.darkGray6,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      onScreen1 ? subText1 : subText2,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkGray7,
                        height: 1.7,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: screenHeight * 0.82,
            child: SizedBox(
              width: screenWidth,
              child: Align(
                alignment: Alignment.center,
                child: GestureDetector(
                  onTap: () => _onContinuePressed(context),
                  child: SvgPicture.asset(
                    AppAssets.onboardingButton,
                    width: 72,
                    height: 72,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onBackPressed() {
    _controller.reverse();
    setState(() => onScreen1 = true);
  }

  void _onContinuePressed(BuildContext context) {
    if (_controller.isAnimating) {
      return;
    } else if (_controller.value == 0) {
      _controller.forward();
      setState(() => onScreen1 = false);
      return;
    } else if (_controller.value == 1) {
      context.replace('/sign_in');
    }
  }
}
