import 'package:flutter/material.dart';

/// The design system contains three types of button
/// `PrimaryButton`, `SecondaryButton` and `PlainButton`
/// each of the button use `BaseButton` with extra configuration
class BaseButton extends StatelessWidget {
  const BaseButton({
    required this.onPressed,
    required this.child,
    required this.backgroundColor,
    required this.side,
    required this.elevation,
    required this.shadowColor,
    required this.borderRadius,
    required this.padding,
    required this.spacing,
    required this.mainAxisSize,
    required this.hideChildWhenBusy,
    required this.disabled,
    required this.isBusy,
    this.overlayColor,
    this.prefixIcon,
    this.suffixIcon,
    Key? key,
  }) : super(key: key);

  final VoidCallback onPressed;
  final Widget child;
  final Color backgroundColor;
  final BorderSide side;
  final double elevation;
  final Color shadowColor;
  final BorderRadius borderRadius;
  final EdgeInsets padding;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final double spacing;
  final Color? overlayColor;
  final MainAxisSize mainAxisSize;
  final bool hideChildWhenBusy;
  final bool disabled;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: disabled ? null : onPressed,
      style: ElevatedButton.styleFrom(
        side: side,
        foregroundColor: overlayColor,
        backgroundColor: backgroundColor,
        padding: EdgeInsets.zero,
        elevation: elevation,
        shadowColor: shadowColor,
        shape: RoundedRectangleBorder(borderRadius: borderRadius),
      ),
      child: Padding(
        padding: padding,
        child: isBusy && hideChildWhenBusy
            ? Center(
                child: prefixIcon,
              )
            : Row(
                mainAxisSize: mainAxisSize,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (prefixIcon != null) prefixIcon!,
                  if (prefixIcon != null) SizedBox(width: spacing),
                  child,
                  if (suffixIcon != null) SizedBox(width: spacing),
                  if (suffixIcon != null) suffixIcon!,
                ],
              ),
      ),
    );
  }
}
