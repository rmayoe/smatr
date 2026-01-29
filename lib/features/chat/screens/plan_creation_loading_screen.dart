import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:practae/features/chat/logic/plan_chat_cubit.dart';
import 'package:practae/routing/routes/route.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';

class PlanCreationLoadingScreen extends StatelessWidget {
  const PlanCreationLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<PlanChatCubit, PlanChatState>(
      listenWhen: (previous, current) =>
          previous.createdPlanId != current.createdPlanId,
      listener: (context, state) {
        if (state.createdPlanId != null) {
          // Navigate to home and clear navigation stack
          context.go(AppRoute.home.route());
        }
      },
      child: PopScope(
        canPop: false,
        child: Scaffold(
          backgroundColor: AppColors.white,
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Loading animation
                    const _LoadingAnimation(),
                    const SizedBox(height: 32),
                    // Title
                    Text(
                      'Creating your plan...',
                      style: AppFonts.titleLarge(),
                    ),
                    const SizedBox(height: 12),
                    // Subtitle
                    Text(
                      'Setting up your personalized learning journey',
                      style: AppFonts.bodySmall(color: AppColors.darkGray7),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingAnimation extends StatefulWidget {
  const _LoadingAnimation();

  @override
  State<_LoadingAnimation> createState() => _LoadingAnimationState();
}

class _LoadingAnimationState extends State<_LoadingAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.coral.withValues(alpha: 0.1),
            ),
            child: const Center(
              child: SizedBox(
                width: 48,
                height: 48,
                child: CircularProgressIndicator(
                  color: AppColors.coral,
                  strokeWidth: 3,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
