import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:flutter/material.dart';

class AppTheme {
  ThemeData lightTheme() => _baseTheme(_lightColorScheme);

  static const _lightColorScheme = ColorScheme.light();

  ThemeData _baseTheme(ColorScheme colorScheme) {
    return ThemeData(
      colorScheme: colorScheme,
      fontFamily: 'Inter',
      // useMaterial3: false,
      inputDecorationTheme: InputDecorationTheme(
        border: _inputBorder(),
        enabledBorder: _inputBorder(),
        focusedBorder: _inputBorder(color: black03),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14),
        hintStyle: AppFonts.bodyMedium(color: black03),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFE3E3E3),
        thickness: 1,
        endIndent: 0,
        indent: 0,
        space: 1,
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 1,
        // activeTrackColor: AppColors.blue,
        // thumbColor: AppColors.blue,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
        overlayShape: SliderComponentShape.noOverlay,
        overlayColor: Colors.transparent,
      ),
      iconTheme: const IconThemeData(
        color: AppColors.iconColor,
      ),
    );
  }

  InputBorder _inputBorder({Color color = black015}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: color),
    );
  }
}
