import 'package:practae/constants/size_config.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:flutter/material.dart';

class OrDivider extends StatelessWidget {
  const OrDivider({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: SizeConfig.safeBlockVertical * 35,
          decoration: BoxDecoration(
            border: Border.all(
              color: AppColors.darkGray,
              width: 0.6,
            ),
          ),
        ),
        Container(
          color: AppColors.white,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: const Text(
            "OR",
            style: TextStyle(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
