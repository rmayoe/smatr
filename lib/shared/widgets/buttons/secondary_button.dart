import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/constants.dart';
import 'package:flutter/material.dart';

import 'package:practae/shared/widgets/buttons/base_button.dart';

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    required this.onPressed,
    required this.child,
    this.textStyle,
    this.isBusy = false,
    this.mainAxisSize = MainAxisSize.min,
    this.backgroundColor = transparent,
    this.color = white,
    this.padding = const EdgeInsets.symmetric(vertical: 11, horizontal: 23),
    this.borderWidth = 1,
    this.borderRadius = const BorderRadius.all(Radius.circular(7)),
    bool iconFirst = true,
    Widget? icon,
    this.spacing = 8,
    this.hideChildWhenBusy = false,
    this.disabled = false,
    Key? key,
  })  : _textSize = 14,
        _progressSize = 12,
        _progressStrokeWidth = 3,
        prefixIcon = iconFirst ? icon : null,
        suffixIcon = iconFirst ? null : icon,
        super(key: key);
  const SecondaryButton.mini({
    required this.onPressed,
    required this.child,
    this.textStyle,
    this.isBusy = false,
    this.mainAxisSize = MainAxisSize.min,
    this.backgroundColor = transparent,
    this.color = white,
    this.padding = const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
    this.borderWidth = 1,
    this.borderRadius = const BorderRadius.all(Radius.circular(6)),
    bool iconFirst = true,
    Widget? icon,
    this.spacing = 8,
    this.hideChildWhenBusy = false,
    this.disabled = false,
    Key? key,
  })  : _textSize = 12,
        _progressSize = 10,
        _progressStrokeWidth = 2,
        prefixIcon = iconFirst ? icon : null,
        suffixIcon = iconFirst ? null : icon,
        super(key: key);

  const SecondaryButton.big({
    required this.onPressed,
    required this.child,
    this.textStyle,
    this.isBusy = false,
    this.mainAxisSize = MainAxisSize.min,
    this.backgroundColor = transparent,
    this.color = white,
    this.padding = const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
    this.borderWidth = 1,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
    bool iconFirst = true,
    Widget? icon,
    this.spacing = 8,
    this.hideChildWhenBusy = false,
    this.disabled = false,
    Key? key,
  })  : _textSize = 16,
        _progressSize = 14,
        _progressStrokeWidth = 4,
        prefixIcon = iconFirst ? icon : null,
        suffixIcon = iconFirst ? null : icon,
        super(key: key);

  final VoidCallback onPressed;

  final Widget child;

  /// Shows progress indicator when set to true
  final bool isBusy;

  final Color backgroundColor;

  /// The color of the text if no text style is provided and
  /// the color of the progress indicator, defaults to `white`
  final Color color;

  final EdgeInsets padding;

  final double borderWidth;

  final BorderRadius borderRadius;

  /// Specify if child should be hidden when loading
  final bool hideChildWhenBusy;

  /// Represent the text style of the child widget
  /// 12 for mini, 14 for default and 16 for big
  final TextStyle? textStyle;

  final Widget? prefixIcon;

  final Widget? suffixIcon;

  /// Space between the progress indicator/suffix/prefix and the child
  final double spacing;

  /// Makes the button fill the available width when set to max
  final MainAxisSize mainAxisSize;

  /// Put the button in its diabled state
  final bool disabled;

  final double _progressSize;
  final double _progressStrokeWidth;
  final double _textSize;

  @override
  Widget build(BuildContext context) {
    final style = textStyle ??
        AppFonts.bodyMedium(
          fontWeight: semiBold,
          color: color,
        ).copyWith(fontSize: _textSize);

    return BaseButton(
      onPressed: isBusy ? () {} : onPressed,
      backgroundColor: backgroundColor,
      side: BorderSide(
        color: white.withOpacity(0.5),
        width: borderWidth,
      ),
      elevation: 0,
      shadowColor: white,
      borderRadius: borderRadius,
      mainAxisSize: mainAxisSize,
      spacing: spacing,
      padding: padding,
      isBusy: isBusy,
      hideChildWhenBusy: hideChildWhenBusy,
      disabled: disabled,
      prefixIcon: isBusy
          ? SizedBox(
              height: _progressSize,
              width: _progressSize,
              child: CircularProgressIndicator(
                color: color,
                strokeWidth: _progressStrokeWidth,
              ),
            )
          : prefixIcon,
      suffixIcon: suffixIcon,
      child: Row(
        children: [
          DefaultTextStyle(
            style: Theme.of(context).textTheme.bodyMedium?.merge(style) ?? style,
            child: child,
          ),
        ],
      ),
    );
  }
}
