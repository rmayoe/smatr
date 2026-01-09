import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/constants.dart';
import 'package:flutter/material.dart';

class AppFonts {
  // /// 30 - extraBold
  // static TextStyle headline1({
  //   Color? color,
  //   FontWeight fontWeight = extraBold,
  // }) {
  //   return _baseTextStyle(
  //     color: color,
  //     fontSize: 30,
  //     fontWeight: fontWeight,
  //   );
  // }

  // /// 28 - bold
  // static TextStyle headline2({
  //   Color? color,
  //   FontWeight fontWeight = bold,
  // }) {
  //   return _baseTextStyle(
  //     color: color,
  //     fontSize: 28,
  //     fontWeight: fontWeight,
  //   );
  // }

  // /// 24 - bold
  // static TextStyle headline3({
  //   Color? color,
  //   FontWeight fontWeight = bold,
  // }) {
  //   return _baseTextStyle(
  //     color: color,
  //     fontSize: 24,
  //     fontWeight: fontWeight,
  //   );
  // }

  /// 24 - bold
  static TextStyle titleLarge({
    Color? color,
    FontWeight fontWeight = bold,
  }) {
    return _baseTextStyle(
      color: color,
      fontSize: 24,
      fontWeight: fontWeight,
    );
  }

  /// 17 - bold
  static TextStyle titleMedium({
    Color? color,
    FontWeight fontWeight = bold,
  }) {
    return _baseTextStyle(
      color: color,
      fontSize: 17,
      fontWeight: fontWeight,
    );
  }

  /// 16 - semiBold
  static TextStyle bodyLarge({
    Color? color,
    FontWeight fontWeight = semiBold,
  }) {
    return _baseTextStyle(
      color: color,
      fontSize: 16,
      fontWeight: fontWeight,
    );
  }

  /// 14 - semiBold
  static TextStyle bodyMedium({
    Color? color,
    FontWeight fontWeight = semiBold,
  }) {
    return _baseTextStyle(
      color: color,
      fontSize: 14,
      fontWeight: fontWeight,
    );
  }

  /// 12 - medium
  static TextStyle bodySmall({
    Color? color,
    FontWeight fontWeight = medium,
  }) {
    return _baseTextStyle(
      color: color,
      fontSize: 12,
      fontWeight: fontWeight,
    );
  }

  static TextStyle _baseTextStyle({
    Color? color = AppColors.text,
    double? fontSize,
    FontWeight? fontWeight,
    double? letterSpacing,
    double? height,
  }) {
    return TextStyle(
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      height: height,
    );
  }
}
