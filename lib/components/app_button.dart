import 'package:practae/enums/button_variant.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:flutter/material.dart';

class AppButton extends StatelessWidget {
  final String? label;
  final IconData? icon;
  final void Function()? onPressed;
  final ButtonVariant variant;
  final Color primaryColor;
  final double borderRadius;
  final bool iconStart;
  final EdgeInsetsGeometry padding;

  const AppButton({
    super.key,
    this.label,
    this.icon,
    required this.onPressed,
    this.variant = ButtonVariant.solid,
    this.primaryColor = const Color(0xFF743C59),
    this.borderRadius = 12.0,
    this.iconStart = true,
    this.padding = const EdgeInsets.symmetric(
      vertical: 13.0,
      horizontal: 6,
    ),
  });

  @override
  Widget build(BuildContext context) {
    final isOutline = variant == ButtonVariant.outline;
    final isClear = variant == ButtonVariant.clear;

    return ElevatedButton(
      onPressed: onPressed,
      style: ButtonStyle(
        backgroundColor: isOutline || isClear
            ? const WidgetStatePropertyAll(AppColors.white)
            : WidgetStatePropertyAll(primaryColor),
        foregroundColor:
        WidgetStatePropertyAll(isOutline || isClear ? primaryColor : Colors.white),
        overlayColor: WidgetStatePropertyAll(primaryColor.withAlpha(25)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            side: isOutline ? BorderSide(color: primaryColor, width: 1.0) : BorderSide.none,
          ),
        ),
        elevation: const WidgetStatePropertyAll(0),
      ),
      child: Padding(
        padding: padding,
        child: Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          children: iconStart
              ? [
                  if (icon != null) ...[
                    Icon(icon, size: 20.0),
                    if (label != null) const SizedBox(width: 8.0),
                  ],
                  if (label != null)
                    Text(
                      label!,
                      style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w600,
                        color: isOutline ? primaryColor : null,
                      ),
                    ),
                ]
              : [
                  if (label != null)
                    Text(
                      label!,
                      style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w600,
                        color: isOutline ? primaryColor : null,
                      ),
                    ),
                  if (icon != null) ...[
                    if (label != null) const SizedBox(width: 8.0),
                    Icon(icon, size: 20.0),
                  ],
                ],
        ),
      ),
    );
  }
}
