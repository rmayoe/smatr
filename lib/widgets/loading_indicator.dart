import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_images.dart';

/// Professional loading indicator using circle, triangle, and square shapes.
/// The shapes fade in one after another: circle → triangle → square.
class LoadingIndicator extends StatefulWidget {
  /// Size of each shape
  final double size;

  /// Color to apply to the shapes (defaults to the original purple #903C8D)
  final Color? color;

  /// Spacing between shapes
  final double spacing;

  const LoadingIndicator({super.key, this.size = 9, this.color, this.spacing = 2});

  @override
  State<LoadingIndicator> createState() => _LoadingIndicatorState();
}

class _LoadingIndicatorState extends State<LoadingIndicator> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacityCircle;
  late final Animation<double> _opacityTriangle;
  late final Animation<double> _opacitySquare;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat();

    // Staggered opacity animations: circle → triangle → square
    // Each shape fades in during its interval, stays visible briefly, then fades out
    _opacityCircle =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 0.2, end: 1.0), weight: 1),
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 1),
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.2), weight: 1),
        ]).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.0, 0.5, curve: Curves.easeInOut),
          ),
        );

    _opacityTriangle =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 0.2, end: 1.0), weight: 1),
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 1),
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.2), weight: 1),
        ]).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.2, 0.7, curve: Curves.easeInOut),
          ),
        );

    _opacitySquare =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 0.2, end: 1.0), weight: 1),
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 1),
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.2), weight: 1),
        ]).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.4, 0.9, curve: Curves.easeInOut),
          ),
        );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorFilter = widget.color != null
        ? ColorFilter.mode(widget.color!, BlendMode.srcIn)
        : null;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Circle
            Opacity(
              opacity: _opacityCircle.value,
              child: SvgPicture.asset(
                AppImages.loadCircle,
                width: widget.size,
                height: widget.size,
                colorFilter: colorFilter,
              ),
            ),
            SizedBox(width: widget.spacing),
            // Triangle
            Opacity(
              opacity: _opacityTriangle.value,
              child: SvgPicture.asset(
                AppImages.loadTriangle,
                width: widget.size,
                height: widget.size,
                colorFilter: colorFilter,
              ),
            ),
            SizedBox(width: widget.spacing),
            // Square
            Opacity(
              opacity: _opacitySquare.value,
              child: SvgPicture.asset(
                AppImages.loadSquare,
                width: widget.size,
                height: widget.size,
                colorFilter: colorFilter,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Centered loading indicator for full-screen or container loading states
class LoadingOverlay extends StatelessWidget {
  /// Size of each shape
  final double size;

  /// Color to apply to the shapes
  final Color? color;

  /// Optional message to show below the indicator
  final String? message;

  /// Text style for the message
  final TextStyle? messageStyle;

  const LoadingOverlay({super.key, this.size = 9, this.color, this.message, this.messageStyle});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LoadingIndicator(size: size, color: color),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style:
                  messageStyle ??
                  TextStyle(
                    fontSize: 14,
                    color: color ?? AppColors.text01,
                    fontWeight: FontWeight.w500,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
