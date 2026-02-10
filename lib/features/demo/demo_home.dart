import 'package:flutter/material.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/widgets/loading_indicator.dart';

class DemoHome extends StatefulWidget {
  const DemoHome({super.key});

  @override
  State<DemoHome> createState() => _DemoHomeState();
}

class _DemoHomeState extends State<DemoHome> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Loading Indicator Demo'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Default Loading Indicator
            _DemoSection(
              title: 'Default',
              subtitle: 'Standard loading indicator',
              child: const LoadingIndicator(),
            ),

            const SizedBox(height: 32),

            // Different sizes
            _DemoSection(
              title: 'Sizes',
              subtitle: 'Small, medium, and large variants',
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: const [
                  LoadingIndicator(size: 12),
                  LoadingIndicator(size: 20),
                  LoadingIndicator(size: 32),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Custom colors
            _DemoSection(
              title: 'Colors',
              subtitle: 'Custom color variants',
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: const [
                  LoadingIndicator(color: AppColors.coral),
                  LoadingIndicator(color: Colors.blue),
                  LoadingIndicator(color: Colors.green),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Loading Overlay with message
            _DemoSection(
              title: 'Loading Overlay',
              subtitle: 'With optional message',
              child: Container(
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const LoadingOverlay(size: 20, message: 'Loading your content...'),
              ),
            ),

            const SizedBox(height: 32),

            // In context - Button example
            _DemoSection(
              title: 'Button Context',
              subtitle: 'Loading state in a button',
              child: Row(
                children: [
                  _LoadingButton(isLoading: true, label: 'Saving...'),
                  const SizedBox(width: 16),
                  _LoadingButton(isLoading: false, label: 'Save'),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Dark background
            _DemoSection(
              title: 'Dark Background',
              subtitle: 'With light colors',
              child: Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: AppColors.dark,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: const [
                    LoadingIndicator(color: Colors.white),
                    LoadingIndicator(size: 12, color: Colors.white),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DemoSection extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _DemoSection({required this.title, required this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppFonts.titleMedium()),
        const SizedBox(height: 4),
        Text(subtitle, style: AppFonts.bodySmall(color: AppColors.text02)),
        const SizedBox(height: 16),
        child,
      ],
    );
  }
}

class _LoadingButton extends StatelessWidget {
  final bool isLoading;
  final String label;

  const _LoadingButton({required this.isLoading, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.buttonDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLoading) ...[
            const LoadingIndicator(size: 5, color: Colors.white),
            const SizedBox(width: 8),
          ],
          Text(label, style: AppFonts.bodySmall(color: Colors.white)),
        ],
      ),
    );
  }
}
