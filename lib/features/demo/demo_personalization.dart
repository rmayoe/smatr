import 'package:flutter/material.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/constants.dart';

class DemoPersonalization extends StatefulWidget {
  const DemoPersonalization({super.key});

  @override
  State<DemoPersonalization> createState() => _DemoPersonalizationState();
}

class _DemoPersonalizationState extends State<DemoPersonalization> {
  final TextEditingController _optionController = TextEditingController();
  final Set<int> _selectedOptions = {};
  final List<String> _options = [
    'Practice self - discipline & consistency',
    'Practice self - discipline & consistency',
    'Practice self - discipline & consistency',
  ];

  int _currentStep = 3;
  final int _totalSteps = 4;

  @override
  void dispose() {
    _optionController.dispose();
    super.dispose();
  }

  void _toggleOption(int index) {
    setState(() {
      if (_selectedOptions.contains(index)) {
        _selectedOptions.remove(index);
      } else {
        _selectedOptions.add(index);
      }
    });
  }

  void _addOption() {
    if (_optionController.text.trim().isEmpty) return;
    setState(() {
      _options.add(_optionController.text.trim());
      _optionController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _PersonalizationHeader(
              currentStep: _currentStep,
              totalSteps: _totalSteps,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.circle, size: 24, color: Colors.grey.shade400),
                        const SizedBox(width: 8),
                        Icon(Icons.change_history, size: 24, color: Colors.grey.shade400),
                        const SizedBox(width: 8),
                        Icon(Icons.square, size: 24, color: Colors.grey.shade600),
                      ],
                    ),
                    const SizedBox(height: 40),
                    Text(
                      "What's your focus right now",
                      style: AppFonts.titleMedium(color: AppColors.text, fontWeight: semiBold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    ...List.generate(
                      _options.length,
                      (index) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _OptionPill(
                          text: _options[index],
                          isSelected: _selectedOptions.contains(index),
                          onTap: () => _toggleOption(index),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _NextButton(
                      onTap: () {
                        // Handle next action
                      },
                    ),
                  ],
                ),
              ),
            ),
            _OptionsInput(controller: _optionController, onSend: _addOption),
          ],
        ),
      ),
    );
  }
}

class _PersonalizationHeader extends StatelessWidget {
  const _PersonalizationHeader({
    required this.currentStep,
    required this.totalSteps,
    required this.onBack,
  });

  final int currentStep;
  final int totalSteps;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          const _BackButton(),
          const SizedBox(width: 16),
          const Spacer(),
          SizedBox(width: 100, child: _ProgressBar(progress: currentStep / totalSteps)),
          const Spacer(),
          const SizedBox(width: 16),
          Text('$currentStep/$totalSteps', style: AppFonts.bodySmall(color: AppColors.text01)),
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).maybePop(),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: const Color(0xFFF7F7F7),
          shape: BoxShape.circle,
          border: Border.all(color: black015),
        ),
        child: Icon(Icons.arrow_back_ios_new, size: 13, color: AppColors.text04),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.progress});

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
        widthFactor: progress,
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

class _OptionPill extends StatelessWidget {
  const _OptionPill({required this.text, required this.isSelected, required this.onTap});

  final String text;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        decoration: BoxDecoration(
          color: isSelected ? Colors.grey.shade100 : Colors.white,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: isSelected ? AppColors.text01 : Colors.grey.shade300),
        ),
        child: Text(
          text,
          style: AppFonts.bodyMedium(color: AppColors.text03, fontWeight: medium),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _NextButton extends StatelessWidget {
  const _NextButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        decoration: BoxDecoration(color: AppColors.text, borderRadius: BorderRadius.circular(32)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Next',
              style: AppFonts.bodyMedium(color: Colors.white, fontWeight: medium),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward, size: 18, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _OptionsInput extends StatelessWidget {
  const _OptionsInput({required this.controller, required this.onSend});

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(32),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: 'Type more options',
                  hintStyle: AppFonts.bodySmall(color: AppColors.text02),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.all(8),
                ),
                style: AppFonts.bodySmall(color: AppColors.text),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onSend,
              child: Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_upward, size: 16, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
