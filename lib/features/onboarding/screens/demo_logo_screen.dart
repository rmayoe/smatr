import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_images.dart';

class DemoLogoScreen extends StatelessWidget {
  const DemoLogoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Center(child: SvgPicture.asset(AppImages.logo, width: 70)),
    );
  }
}
