import 'package:flutter/material.dart';

/// Reusable typewriter text widget with fast typing animation.
/// Can be used across the app for ChatGPT-like text reveal effects.
class TypewriterText extends StatefulWidget {
  const TypewriterText({
    required this.text,
    required this.style,
    this.charsPerTick = 3,
    this.tickDuration = const Duration(milliseconds: 10),
    this.onComplete,
    super.key,
  });

  /// The full text to type out
  final String text;

  /// Text style to apply
  final TextStyle style;

  /// Number of characters to reveal per tick (default: 3 for fast typing)
  final int charsPerTick;

  /// Duration between ticks (default: 10ms for fast typing)
  final Duration tickDuration;

  /// Callback when typing animation completes
  final VoidCallback? onComplete;

  @override
  State<TypewriterText> createState() => TypewriterTextState();
}

class TypewriterTextState extends State<TypewriterText> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<int> _charCount;

  @override
  void initState() {
    super.initState();
    _initAnimation();
  }

  @override
  void didUpdateWidget(TypewriterText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _controller.dispose();
      _initAnimation();
    }
  }

  void _initAnimation() {
    final totalChars = widget.text.length;
    if (totalChars == 0) {
      _controller = AnimationController(duration: Duration.zero, vsync: this);
      _charCount = AlwaysStoppedAnimation(0);
      return;
    }

    final totalDuration = Duration(
      milliseconds: (totalChars / widget.charsPerTick).ceil() * widget.tickDuration.inMilliseconds,
    );

    _controller = AnimationController(duration: totalDuration, vsync: this);

    _charCount = IntTween(begin: 0, end: totalChars).animate(_controller)
      ..addListener(() => setState(() {}))
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onComplete?.call();
        }
      });

    _controller.forward();
  }

  /// Skip animation and show full text immediately
  void skipToEnd() {
    _controller.value = 1.0;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayedText = widget.text.substring(0, _charCount.value);
    return Text(displayedText, style: widget.style);
  }
}

/// Blinking cursor widget for typewriter effect
class TypewriterCursor extends StatefulWidget {
  const TypewriterCursor({
    this.color,
    this.width = 8,
    this.height = 20,
    super.key,
  });

  final Color? color;
  final double width;
  final double height;

  @override
  State<TypewriterCursor> createState() => _TypewriterCursorState();
}

class _TypewriterCursorState extends State<TypewriterCursor> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _controller.value,
          child: Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: widget.color ?? Theme.of(context).primaryColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      },
    );
  }
}
