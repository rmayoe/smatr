import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/app_images.dart';
import 'package:practae/shared/utils/constants.dart';
import 'package:practae/widgets/loading_indicator.dart';

/// Background color for agent creation screens
const agentCreationBackgroundColor = Color(0xFFFEFBF6);

/// Bottom text input for agent creation flow
class AgentCreationInput extends StatelessWidget {
  const AgentCreationInput({
    super.key,
    required this.controller,
    required this.onSend,
    this.hintText = 'Enter a topic',
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 27, vertical: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: white,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: black015),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: hintText,
                  hintStyle: AppFonts.bodyMedium(color: AppColors.text02),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.all(8),
                ),
                style: AppFonts.bodyMedium(color: AppColors.text),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onSend,
              child: Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(color: AppColors.purple, shape: BoxShape.circle),
                child: Center(child: SvgPicture.asset(AppImages.arrowUp)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Next/Done button for agent creation flow
class AgentCreationNextButton extends StatelessWidget {
  const AgentCreationNextButton({
    super.key,
    required this.onTap,
    this.label = 'Next',
    this.icon = Icons.arrow_forward,
    this.isActive = true,
  });

  final VoidCallback onTap;
  final String label;
  final IconData icon;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.purple : AppColors.purple.withOpacity(0.4);
    return Align(
      alignment: Alignment.center,
      child: GestureDetector(
        onTap: isActive ? onTap : null,
        child: Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.transparent,
            border: Border.all(color: color, width: 1.5),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppFonts.bodyMedium(color: color, fontWeight: bold),
              ),
              const SizedBox(width: 8),
              Icon(icon, size: 16, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

/// Close button for agent creation flow header
class AgentCreationCloseButton extends StatelessWidget {
  const AgentCreationCloseButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: SvgPicture.asset(AppImages.close),
      ),
    );
  }
}

/// Progress bar for agent creation flow
class AgentCreationProgressBar extends StatelessWidget {
  const AgentCreationProgressBar({super.key, required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 6,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(3),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress.clamp(0.0, 1.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade400,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }
}

/// Question box (speech bubble) for agent creation flow
class AgentCreationQuestionBox extends StatelessWidget {
  const AgentCreationQuestionBox({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: white,
        border: Border.all(color: const Color(0xFFBABABA)),
        borderRadius: const BorderRadius.all(
          Radius.circular(18),
        ).copyWith(topLeft: const Radius.circular(0)),
        boxShadow: [BoxShadow(offset: const Offset(0, 7), blurRadius: 1, color: black007)],
      ),
      child: Text(
        text,
        style: AppFonts.bodyLarge(color: AppColors.text, fontWeight: extraBold),
      ),
    );
  }
}

/// Header with progress bar and close button for agent creation flow
class AgentCreationHeader extends StatelessWidget {
  const AgentCreationHeader({
    super.key,
    required this.progress,
    required this.onClose,
    this.currentStep,
    this.totalSteps,
  });

  final double progress;
  final VoidCallback onClose;
  final int? currentStep;
  final int? totalSteps;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 27, vertical: 16).copyWith(bottom: 0),
      child: Row(
        children: [
          SizedBox(width: 100, child: AgentCreationProgressBar(progress: progress)),
          if (currentStep != null && totalSteps != null) ...[
            const SizedBox(width: 12),
            Text('$currentStep/$totalSteps', style: AppFonts.bodySmall(color: AppColors.text02)),
          ],
          const Spacer(),
          AgentCreationCloseButton(onTap: onClose),
        ],
      ),
    );
  }
}

/// Animated next button wrapper for agent creation flow
class AnimatedNextButton extends StatelessWidget {
  const AnimatedNextButton({
    super.key,
    required this.isVisible,
    required this.onTap,
    this.label = 'Next',
    this.icon = Icons.arrow_forward,
  });

  final bool isVisible;
  final VoidCallback onTap;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.3),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
            child: child,
          ),
        );
      },
      child: isVisible
          ? Padding(
              padding: const EdgeInsets.only(left: 24, right: 24, bottom: 16),
              child: AgentCreationNextButton(
                key: const ValueKey('next_button'),
                onTap: onTap,
                label: label,
                icon: icon,
              ),
            )
          : const SizedBox.shrink(key: ValueKey('empty')),
    );
  }
}

/// Loading state for agent creation flow
class AgentCreationLoadingState extends StatelessWidget {
  const AgentCreationLoadingState({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: agentCreationBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const LoadingIndicator(),
            const SizedBox(height: 24),
            Text(message, style: AppFonts.bodyMedium(color: AppColors.text03)),
          ],
        ),
      ),
    );
  }
}
